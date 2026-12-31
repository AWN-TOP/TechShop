import 'package:firebase_core/firebase_core.dart';

/// Configuration Firebase.
///
/// Ce fichier est un espace réservé. Générez la vraie configuration avec :
///   dart pub global activate flutterfire_cli
///   flutterfire configure
/// Puis remplacez ce fichier par celui généré (isConfigured passera à true).
class DefaultFirebaseOptions {
  static const bool isConfigured = false;

  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase n\'est pas configuré. Exécutez "flutterfire configure".',
    );
  }
}
