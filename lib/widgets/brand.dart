import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'animations.dart';

/// "EAGLE® — MOTORS —" wordmark as defined in the brand guidelines.
class EagleWordmark extends StatelessWidget {
  const EagleWordmark({super.key, this.color = EagleColors.white, this.size = 46});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final line = Container(width: size * 0.95, height: 2, color: color.withValues(alpha: 0.8));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('EAGLE', style: EagleText.display(size, color: color, italic: true).copyWith(height: 1)),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 2),
          child: Text('®', style: EagleText.body(size * 0.3, color: color, weight: FontWeight.w600)),
        ),
      ]),
      const SizedBox(height: 6),
      Row(mainAxisSize: MainAxisSize.min, children: [
        line,
        const SizedBox(width: 10),
        Text(
          'MOTORS',
          style: EagleText.body(size * 0.33, color: color, weight: FontWeight.w700)
              .copyWith(letterSpacing: size * 0.15),
        ),
        const SizedBox(width: 4),
        line,
      ]),
    ]);
  }
}

/// Small horizontal lockup for app bars.
class EagleMiniLockup extends StatelessWidget {
  const EagleMiniLockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Hero(tag: 'eagle-emblem', child: Image.asset(EagleAssets.emblem, width: 40, height: 40)),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('EAGLE',
            style: EagleText.display(19, color: EagleColors.maroon, italic: true).copyWith(height: 1)),
        Text('MOTORS',
            style: EagleText.body(9, weight: FontWeight.w700).copyWith(letterSpacing: 4, height: 1.3)),
      ]),
    ]);
  }
}

/// Maroon gradient pill button with a shimmer sweep and press animation.
class EaglePrimaryButton extends StatelessWidget {
  const EaglePrimaryButton({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: EagleColors.maroon.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Shimmer(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [EagleColors.maroon, EagleColors.maroonLight]),
            ),
            alignment: Alignment.center,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(label, style: EagleText.body(18, color: Colors.white, weight: FontWeight.w700)),
              const SizedBox(width: 12),
              const NudgingArrow(color: Colors.white),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Arrow icon that nudges right repeatedly, inviting a tap.
class NudgingArrow extends StatefulWidget {
  const NudgingArrow({super.key, required this.color});
  final Color color;

  @override
  State<NudgingArrow> createState() => _NudgingArrowState();
}

class _NudgingArrowState extends State<NudgingArrow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
        offset: Offset(4 * Curves.easeInOut.transform(_c.value), 0),
        child: child,
      ),
      child: Icon(Icons.arrow_forward_rounded, color: widget.color, size: 22),
    );
  }
}

/// Thin coral swoosh lines used at screen bottoms.
class CoralSwoosh extends StatelessWidget {
  const CoralSwoosh({super.key, this.fill});
  final Color? fill;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SwooshPainter(fill), size: const Size(double.infinity, 80));
}

class _SwooshPainter extends CustomPainter {
  _SwooshPainter(this.fill);
  final Color? fill;

  @override
  void paint(Canvas canvas, Size s) {
    Path curve(double y0, double y1) => Path()
      ..moveTo(0, s.height * y0)
      ..cubicTo(s.width * .3, s.height * (y0 - .45), s.width * .65, s.height * (y1 + .35),
          s.width, s.height * y1);
    if (fill != null) {
      final p = curve(.62, .3)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close();
      canvas.drawPath(p, Paint()..color = fill!);
    }
    canvas.drawPath(
        curve(.55, .22),
        Paint()
          ..color = EagleColors.coral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    canvas.drawPath(
        curve(.75, .45),
        Paint()
          ..color = EagleColors.coral.withValues(alpha: .45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_SwooshPainter old) => old.fill != fill;
}
