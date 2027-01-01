import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_palette.dart';
import '../../core/app_strings.dart';
import '../../core/constants.dart';
import '../../core/settings_provider.dart';
import '../auth/auth_provider.dart';

class _Slide {
  final IconData icon;
  final String titleKey;
  final String descKey;
  final Color color;
  final List<IconData> satellites;

  const _Slide({
    required this.icon,
    required this.titleKey,
    required this.descKey,
    required this.color,
    this.satellites = const [],
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const List<_Slide> _slides = [
    _Slide(
      icon: Icons.search_rounded,
      titleKey: 'onb_1_title',
      descKey: 'onb_1_desc',
      color: Color(0xFF7B61FF),
      satellites: [
        Icons.laptop_mac_rounded,
        Icons.headphones_rounded,
        Icons.smartphone_rounded,
      ],
    ),
    _Slide(
      icon: Icons.shopping_bag_rounded,
      titleKey: 'onb_2_title',
      descKey: 'onb_2_desc',
      color: Color(0xFFEC4899),
      satellites: [
        Icons.favorite_rounded,
        Icons.add_shopping_cart_rounded,
      ],
    ),
    _Slide(
      icon: Icons.credit_card_rounded,
      titleKey: 'onb_3_title',
      descKey: 'onb_3_desc',
      color: Color(0xFF10B981),
      satellites: [
        Icons.lock_rounded,
        Icons.verified_rounded,
        Icons.payments_rounded,
      ],
    ),
    _Slide(
      icon: Icons.local_shipping_rounded,
      titleKey: 'onb_4_title',
      descKey: 'onb_4_desc',
      color: Color(0xFF3B82F6),
      satellites: [
        Icons.receipt_long_rounded,
        Icons.check_circle_rounded,
      ],
    ),
    _Slide(
      icon: Icons.storefront_rounded,
      titleKey: 'onb_5_title',
      descKey: 'onb_5_desc',
      color: Color(0xFFF59E0B),
      satellites: [
        Icons.place_rounded,
        Icons.phone_rounded,
        Icons.schedule_rounded,
      ],
    ),
    _Slide(
      icon: Icons.notifications_active_rounded,
      titleKey: 'onb_6_title',
      descKey: 'onb_6_desc',
      color: Color(0xFF8B5CF6),
      satellites: [
        Icons.bolt_rounded,
        Icons.local_offer_rounded,
      ],
    ),
    _Slide(
      icon: Icons.translate_rounded,
      titleKey: 'onb_7_title',
      descKey: 'onb_7_desc',
      color: Color(0xFF06B6D4),
      satellites: [
        Icons.language_rounded,
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_done', true);
    } catch (_) {}
    if (!mounted) return;
    final loggedIn = context.read<AuthProvider>().isAuthenticated;
    context.go(loggedIn ? '/catalog' : '/login');
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _pageController.nextPage(
        curve: Curves.easeOutCubic,
        duration: defaultDuration,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  defaultPadding, defaultPadding / 2, defaultPadding, 0),
              child: Row(
                children: [
                  Text(
                    '${_page + 1} / ${_slides.length}',
                    style: TextStyle(
                      color: palette.faint,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: fastDuration,
                    opacity: isLast ? 0 : 1,
                    child: TextButton(
                      onPressed: isLast ? null : _finish,
                      child: Text(
                        tr(context, 'onb_skip'),
                        style: TextStyle(color: palette.muted),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _SlidePage(
                  slide: _slides[i],
                  isLanguagePage: i == 6,
                  isNotificationPage: i == 5,
                  onNext: _next,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Row(
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: fastDuration,
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _page ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _page ? primaryColor : palette.border,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  const Spacer(),
                  if (isLast)
                    SizedBox(
                      width: 150,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _finish,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(tr(context, 'onb_start')),
                      ),
                    )
                  else
                    SizedBox(
                      height: 48,
                      width: 48,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 48),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded,
                            size: 22),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlidePage extends StatelessWidget {
  final _Slide slide;
  final bool isLanguagePage;
  final bool isNotificationPage;
  final VoidCallback onNext;

  const _SlidePage({
    required this.slide,
    this.isLanguagePage = false,
    this.isNotificationPage = false,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final settings = context.watch<SettingsProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: defaultPadding),
      child: Column(
        children: [
          const Spacer(),
          _HeroArt(slide: slide),
          const Spacer(),
          Text(
            tr(context, slide.titleKey),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: defaultPadding / 1.5),
          Text(
            tr(context, slide.descKey),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.muted,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          if (isNotificationPage) ...[
            const SizedBox(height: defaultPadding * 1.2),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onNext,
                    child: Text(tr(context, 'onb_later')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.notifications_active_rounded,
                        size: 18),
                    label: Text(tr(context, 'onb_allow')),
                  ),
                ),
              ],
            ),
          ],
          if (isLanguagePage) ...[
            const SizedBox(height: defaultPadding * 1.2),
            Row(
              children: [
                _LangChip(
                  label: 'Français',
                  code: 'fr',
                  selected: settings.locale.languageCode == 'fr',
                ),
                const SizedBox(width: 8),
                _LangChip(
                  label: 'English',
                  code: 'en',
                  selected: settings.locale.languageCode == 'en',
                ),
                const SizedBox(width: 8),
                _LangChip(
                  label: 'العربية',
                  code: 'ar',
                  selected: settings.locale.languageCode == 'ar',
                ),
              ],
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final String code;
  final bool selected;
  const _LangChip({
    required this.label,
    required this.code,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: GestureDetector(
        onTap: () => context
            .read<SettingsProvider>()
            .setLocale(Locale(code)),
        child: AnimatedContainer(
          duration: fastDuration,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? primaryColor.withValues(alpha: 0.16)
                : palette.card,
            borderRadius: BorderRadius.circular(defaultBorderRadius),
            border: Border.all(
              color: selected ? primaryColor : palette.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            textDirection:
                code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? primaryColor : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroArt extends StatelessWidget {
  final _Slide slide;
  const _HeroArt({required this.slide});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  slide.color.withValues(alpha: 0.30),
                  slide.color.withValues(alpha: 0.06),
                ],
              ),
            ),
          ),
          Container(
            width: 126,
            height: 126,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.card,
              border: Border.all(color: slide.color.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: slide.color.withValues(alpha: 0.25),
                  blurRadius: 26,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(slide.icon, size: 54, color: slide.color),
          ),
          for (var i = 0; i < slide.satellites.length; i++)
            Positioned(
              left: i.isEven ? 6 : null,
              right: i.isOdd ? 6 : null,
              top: 28.0 + i * 62,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(slide.satellites[i],
                    size: 20, color: palette.muted),
              ),
            ),
        ],
      ),
    );
  }
}
