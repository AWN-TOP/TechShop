import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/settings_provider.dart';
import '../../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}

class PushNotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _messageSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _personalSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _announcementSub;
  User? _user;
  SettingsProvider? _settings;
  String? _syncSignature;
  String _listeningUid = '';
  bool _hasSettings = false;
  final Set<String> _shownNotifications = <String>{};

  void initialize() {
    if (kIsWeb) return;
    _initialization ??= _initialize();
  }

  Future<void> _initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _local.initialize(const InitializationSettings(android: android));
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    _messageSub = FirebaseMessaging.onMessage.listen(_showForegroundMessage);
    _tokenRefreshSub = FirebaseMessaging.instance.onRegistered.listen((token) {
      final user = _user;
      if (user != null && (_settings?.notificationsEnabled ?? false)) {
        unawaited(_saveToken(user.uid, token));
      }
    });
  }

  void updateUser(User? user, SettingsProvider settings) {
    initialize();
    final wasEnabled = _settings?.notificationsEnabled ?? false;
    final shouldAsk = _hasSettings &&
        !wasEnabled &&
        settings.notificationsEnabled &&
        user != null;
    _hasSettings = true;
    _user = user;
    _settings = settings;
    _listenToFirestore(user);
    final signature = [
      user?.uid ?? '',
      settings.notificationsEnabled,
      for (final category in SettingsProvider.notificationCategories)
        settings.notificationCategoryEnabled(category),
    ].join('|');
    if (_syncSignature == signature) return;
    _syncSignature = signature;
    unawaited(_syncNotifications(askPermission: shouldAsk));
  }

  Future<void> requestPermissions() {
    if (kIsWeb) return Future.value();
    return _syncNotifications(askPermission: true);
  }

  Future<void> _syncNotifications({bool askPermission = false}) async {
    if (kIsWeb) return;
    try {
      await _initialization;
      final settings = _settings;
      final user = _user;
      if (settings == null) return;
      final messaging = FirebaseMessaging.instance;
      if (user != null) {
        await _db.collection('users').doc(user.uid).set({
          'notificationPreferences': {
            'enabled': settings.notificationsEnabled,
            for (final category in SettingsProvider.notificationCategories)
              category: settings.notificationCategoryEnabled(category),
          },
        }, SetOptions(merge: true));
      }
      if (user != null && settings.notificationsEnabled) {
        if (askPermission) {
          await messaging.requestPermission(
            alert: true,
            badge: true,
            sound: true,
          );
          await _local
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission();
        }
        await messaging.register();
      }
      for (final category in const [
        'discount',
        'store',
        'system',
        'location',
      ]) {
        final enabled = settings.notificationsEnabled &&
            settings.notificationCategoryEnabled(category);
        if (enabled) {
          await messaging.subscribeToTopic(category);
        } else {
          await messaging.unsubscribeFromTopic(category);
        }
      }
    } catch (_) {}
  }

  void _listenToFirestore(User? user) {
    if (kIsWeb) return;
    final uid = user?.uid ?? '';
    if (_listeningUid == uid) return;
    _listeningUid = uid;
    _personalSub?.cancel();
    _announcementSub?.cancel();
    _personalSub = null;
    _announcementSub = null;
    if (user == null) return;

    var personalReady = false;
    _personalSub = _db
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .listen((snapshot) {
      if (!personalReady) {
        personalReady = true;
        return;
      }
      for (final change in snapshot.docChanges) {
        if (change.type != DocumentChangeType.added) continue;
        final data = change.doc.data();
        if (data == null) continue;
        unawaited(_showDocument(
          key: 'personal:${change.doc.id}',
          data: data,
        ));
      }
    }, onError: (_) {});

    var announcementsReady = false;
    _announcementSub = _db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .listen((snapshot) {
      if (!announcementsReady) {
        announcementsReady = true;
        return;
      }
      for (final change in snapshot.docChanges) {
        if (change.type != DocumentChangeType.added) continue;
        final data = change.doc.data();
        if (data == null) continue;
        unawaited(_showDocument(
          key: 'announcement:${change.doc.id}',
          data: data,
        ));
      }
    }, onError: (_) {});
  }

  Future<void> _showDocument({
    required String key,
    required Map<String, dynamic> data,
  }) {
    return _showLocalNotification(
      key: key,
      type: data['type'] as String? ?? 'system',
      title: data['title'] as String?,
      body: data['body'] as String?,
      orderId: data['orderId'] as String?,
    );
  }

  Future<void> _saveToken(String uid, String token) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('fcmTokens')
        .doc(token)
        .set({
      'token': token,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _showForegroundMessage(RemoteMessage message) {
    return _showLocalNotification(
      key: message.data['notificationKey'] ??
          'fcm:${message.messageId ?? DateTime.now()}',
      type: message.data['type'] ?? 'system',
      title: message.notification?.title ?? message.data['title'],
      body: message.notification?.body ?? message.data['body'],
      orderId: message.data['orderId'],
    );
  }

  Future<void> _showLocalNotification({
    required String key,
    required String type,
    String? title,
    String? body,
    String? orderId,
  }) async {
    final settings = _settings;
    if (settings == null || !settings.notificationsEnabled) return;
    if (!settings.notificationCategoryEnabled(type)) return;
    if (title == null && body == null) return;
    if (!_shownNotifications.add(key)) return;
    if (_shownNotifications.length > 200) {
      _shownNotifications.remove(_shownNotifications.first);
    }
    const details = AndroidNotificationDetails(
      'awn_notifications',
      'AWN Notifications',
      channelDescription: 'Orders, payments, discounts and store news',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _local.show(
      key.hashCode & 0x7fffffff,
      title,
      body,
      const NotificationDetails(android: details),
      payload: orderId,
    );
  }

  void dispose() {
    _tokenRefreshSub?.cancel();
    _messageSub?.cancel();
    _personalSub?.cancel();
    _announcementSub?.cancel();
  }
}
