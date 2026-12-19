import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/brand.dart';
import 'onboarding_screen.dart';

/// Animated brand intro: the emblem spins and scales in, a coral ring
/// expands, then the wordmark and tagline rise into place.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(FadeScaleRoute(page: const OnboardingScreen()));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emblemIn = CurvedAnimation(parent: _c, curve: const Interval(0, .45, curve: Curves.elasticOut));
    final ring = CurvedAnimation(parent: _c, curve: const Interval(.25, .7, curve: Curves.easeOut));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.1,
            colors: [EagleColors.maroonGlow, EagleColors.maroon, EagleColors.maroonDeep],
          ),
        ),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 220,
              height: 220,
              child: Stack(alignment: Alignment.center, children: [
                // expanding coral ring
                AnimatedBuilder(
                  animation: ring,
                  builder: (_, __) => Opacity(
                    opacity: (1 - ring.value).clamp(0.0, 1.0),
                    child: Container(
                      width: 120 + 100 * ring.value,
                      height: 120 + 100 * ring.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: EagleColors.coral, width: 3),
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: emblemIn,
                  builder: (_, child) => Transform.rotate(
                    angle: (1 - _c.drive(CurveTween(curve: const Interval(0, .4, curve: Curves.easeOutCubic))).value) *
                        -math.pi,
                    child: Transform.scale(scale: emblemIn.value, child: child),
                  ),
                  child: Hero(
                    tag: 'eagle-emblem',
                    child: Image.asset(EagleAssets.emblem, width: 120, height: 120),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 8),
            StaggeredEntrance(
              controller: _c,
              begin: .45,
              end: .75,
              child: const EagleWordmark(),
            ),
            const SizedBox(height: 12),
            StaggeredEntrance(
              controller: _c,
              begin: .6,
              end: .9,
              child: Text('Drive with Confidence', style: EagleText.accent(17)),
            ),
          ]),
        ),
      ),
    );
  }
}
