import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/brand.dart';
import 'home_screen.dart';

class _Slide {
  const _Slide(this.image, this.title, this.highlight, this.subtitle);
  final String image, title, highlight, subtitle;
}

const _slides = [
  _Slide(EagleAssets.carFront, 'Arrive in Style', 'Own Every Moment',
      'Premium chauffeured cars for\nweddings, graduations & VIP events'),
  _Slide(EagleAssets.carSide, 'A Fleet to Remember', 'Coupe SUV Collection',
      'Hand-picked, spotless and\nready for your big day'),
  _Slide(EagleAssets.carRear, 'Leave an Impression', 'Every Single Time',
      'Professional chauffeurs who\nknow every road in town'),
  _Slide(EagleAssets.carFront, 'Book in Seconds', 'Drive with Confidence',
      'Choose a car, pick a date\nand we take care of the rest'),
];

/// Onboarding: staggered entrance, floating car with breathing glow,
/// swipeable slides with animated text swap and morphing page dots.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _intro.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _getStarted() => Navigator.of(context).pushReplacement(FadeScaleRoute(page: const HomeScreen()));

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_index];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.3,
            colors: [EagleColors.maroonGlow, EagleColors.maroon, EagleColors.maroonDeep],
            stops: [0, .45, 1],
          ),
        ),
        child: SafeArea(
          child: Stack(children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: CoralSwoosh()),
            Column(children: [
              const SizedBox(height: 24),
              // Brand lockup
              StaggeredEntrance(
                controller: _intro,
                begin: 0,
                end: .4,
                offset: const Offset(0, -.3),
                child: Column(children: [
                  Hero(tag: 'eagle-emblem', child: Image.asset(EagleAssets.emblem, width: 84, height: 84)),
                  const SizedBox(height: 10),
                  const EagleWordmark(size: 42),
                  const SizedBox(height: 8),
                  Text('Drive with Confidence', style: EagleText.accent(16).copyWith(color: Colors.white70)),
                ]),
              ),
              // Car carousel
              Expanded(
                child: StaggeredEntrance(
                  controller: _intro,
                  begin: .2,
                  end: .7,
                  offset: const Offset(.6, 0),
                  child: Stack(alignment: Alignment.center, children: [
                    const PulsingGlow(color: EagleColors.coral, width: 380, height: 190),
                    PageView.builder(
                      controller: _pages,
                      itemCount: _slides.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (_, i) => AnimatedBuilder(
                        animation: _pages,
                        builder: (_, child) {
                          // parallax: shrink + fade cars as they move away from centre
                          final page = _pages.hasClients && _pages.position.haveDimensions
                              ? _pages.page ?? 0
                              : 0.0;
                          final d = (page - i).abs().clamp(0.0, 1.0);
                          return Opacity(
                            opacity: 1 - d * .6,
                            child: Transform.scale(scale: 1 - d * .2, child: child),
                          );
                        },
                        child: FloatingWidget(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Image.asset(_slides[i].image, fit: BoxFit.contain),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              // Headline (cross-fades when slide changes)
              StaggeredEntrance(
                controller: _intro,
                begin: .45,
                end: .85,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0, .2), end: Offset.zero).animate(a),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(_index),
                    children: [
                      Text(slide.title, textAlign: TextAlign.center, style: EagleText.display(32, color: Colors.white)),
                      Text(slide.highlight,
                          textAlign: TextAlign.center, style: EagleText.display(32, color: EagleColors.coral)),
                      const SizedBox(height: 12),
                      Text(slide.subtitle,
                          textAlign: TextAlign.center, style: EagleText.body(16, color: Colors.white70)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _Dots(count: _slides.length, index: _index),
              const SizedBox(height: 28),
              StaggeredEntrance(
                controller: _intro,
                begin: .65,
                end: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: _GetStartedButton(onTap: _getStarted),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => _pages.nextPage(
                    duration: const Duration(milliseconds: 500), curve: Curves.easeOutCubic),
                child: Text('Learn More',
                    style: EagleText.body(15, color: Colors.white).copyWith(
                        decoration: TextDecoration.underline, decorationColor: Colors.white)),
              ),
              const SizedBox(height: 24),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});
  final int count, index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutBack,
          margin: const EdgeInsets.symmetric(horizontal: 4.5),
          width: active ? 26 : 9,
          height: 9,
          decoration: BoxDecoration(
            color: active ? EagleColors.coral : Colors.white.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}

class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: Stack(alignment: Alignment.center, children: [
          Text('Get Started', style: EagleText.body(18, color: EagleColors.maroon, weight: FontWeight.w700)),
          Positioned(
            right: 9,
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(color: EagleColors.maroon, shape: BoxShape.circle),
              child: const Center(child: NudgingArrow(color: Colors.white)),
            ),
          ),
        ]),
      ),
    );
  }
}
