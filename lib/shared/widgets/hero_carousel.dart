import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_palette.dart';
import '../../core/constants.dart';

class _HeroSlide {
  final String title;
  final String subtitle;
  final String image;
  final String category;
  final List<Color> gradient;

  const _HeroSlide({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.category,
    required this.gradient,
  });
}

const List<_HeroSlide> _slides = [
  _HeroSlide(
    title: 'La nouvelle ère\ndu gaming',
    subtitle: 'Setup Gamer • dès 12 999 MAD',
    image: 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=900',
    category: 'Setup gamer',
    gradient: [Color(0xFF2B1B4D), Color(0xFF1B1230)],
  ),
  _HeroSlide(
    title: 'PC Gamer\nnouvelle génération',
    subtitle: 'RTX 40 Series • jusqu\'à -20 %',
    image: 'https://images.unsplash.com/photo-1593640408182-31c70c8268f5?w=900',
    category: 'PC gamers',
    gradient: [Color(0xFF221A3D), Color(0xFF141021)],
  ),
  _HeroSlide(
    title: 'Claviers\nmécaniques',
    subtitle: 'Périphériques • dès 899 MAD',
    image: 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=900',
    category: 'Périphériques',
    gradient: [Color(0xFF1E2340), Color(0xFF12141F)],
  ),
];

class HeroCarousel extends StatefulWidget {
  final ValueChanged<String> onTapCategory;
  const HeroCarousel({super.key, required this.onTapCategory});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _controller =
      PageController(viewportFraction: 0.96);
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % _slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        SizedBox(
          height: 168,
          child: PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final slide = _slides[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(defaultBorderRadius * 1.4),
                  onTap: () => widget.onTapCategory(slide.category),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: slide.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.circular(defaultBorderRadius * 1.4),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -18,
                          top: 0,
                          bottom: 0,
                          width: 190,
                          child: Opacity(
                            opacity: 0.95,
                            child: CachedNetworkImage(
                              imageUrl: slide.image,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => const SizedBox(),
                              errorWidget: (_, _, _) => const SizedBox(),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: 190,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  slide.gradient[1],
                                  slide.gradient[1].withValues(alpha: 0.0),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(defaultPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                slide.title,
                                style: const TextStyle(
                                  fontFamily: grandisExtendedFont,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                slide.subtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFCFC6E8),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Découvrir',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1B1230),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _index == i ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _index == i ? primaryColor : palette.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
