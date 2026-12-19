import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Fades + slides its child in, driven by a slice [begin]..[end] of a parent
/// controller. Used to build staggered entrance sequences.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.controller,
    required this.begin,
    required this.end,
    required this.child,
    this.offset = const Offset(0, 0.25),
    this.scaleFrom = 1.0,
  });

  final AnimationController controller;
  final double begin;
  final double end;
  final Offset offset;
  final double scaleFrom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: offset, end: Offset.zero).animate(curved),
        child: ScaleTransition(
          scale: Tween(begin: scaleFrom, end: 1.0).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

/// Gently bobs its child up and down forever (the "floating car" effect).
class FloatingWidget extends StatefulWidget {
  const FloatingWidget({
    super.key,
    required this.child,
    this.amplitude = 8,
    this.duration = const Duration(milliseconds: 2800),
  });

  final Widget child;
  final double amplitude;
  final Duration duration;

  @override
  State<FloatingWidget> createState() => _FloatingWidgetState();
}

class _FloatingWidgetState extends State<FloatingWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final t = Curves.easeInOutSine.transform(_c.value);
        return Transform.translate(offset: Offset(0, -widget.amplitude * t), child: child);
      },
    );
  }
}

/// Soft radial glow that breathes (pulses opacity and scale).
class PulsingGlow extends StatefulWidget {
  const PulsingGlow({super.key, required this.color, this.width = 400, this.height = 200});

  final Color color;
  final double width;
  final double height;

  @override
  State<PulsingGlow> createState() => _PulsingGlowState();
}

class _PulsingGlowState extends State<PulsingGlow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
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
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.scale(
          scale: 0.9 + 0.15 * t,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.all(Radius.elliptical(widget.width, widget.height)),
              gradient: RadialGradient(colors: [
                widget.color.withValues(alpha: 0.30 + 0.25 * t),
                widget.color.withValues(alpha: 0),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// Shrinks slightly while pressed, springs back on release.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.onTap, this.scale = 0.95});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// A light sweep that passes across its child every few seconds.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child, this.borderRadius = 30});

  final Widget child;
  final double borderRadius;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                // Sweep during the first 40% of each cycle, rest otherwise.
                final p = (_c.value / 0.4).clamp(0.0, 1.0);
                return FractionalTranslation(
                  translation: Offset(-1.2 + 2.4 * p, 0),
                  child: Transform.rotate(
                    angle: 0.35,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.28),
                          Colors.white.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ]),
    );
  }
}

/// Falling, spinning confetti in brand colours.
class ConfettiLayer extends StatefulWidget {
  const ConfettiLayer({super.key, required this.colors, this.count = 26});

  final List<Color> colors;
  final int count;

  @override
  State<ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<ConfettiLayer> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final r = math.Random(7);
    _pieces = List.generate(widget.count, (i) {
      return _Piece(
        x: r.nextDouble(),
        phase: r.nextDouble(),
        speed: 0.6 + r.nextDouble() * 0.8,
        spin: (r.nextDouble() - 0.5) * 12,
        sway: 8 + r.nextDouble() * 18,
        color: widget.colors[i % widget.colors.length],
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(_pieces, _c.value),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece({
    required this.x,
    required this.phase,
    required this.speed,
    required this.spin,
    required this.sway,
    required this.color,
  });
  final double x, phase, speed, spin, sway;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);
  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final progress = (t * p.speed + p.phase) % 1.0;
      final y = progress * size.height;
      final x = p.x * size.width + math.sin(progress * math.pi * 4) * p.sway;
      // fade out near the bottom
      final alpha = (1 - progress).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.spin);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -2, 10, 4), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Fade + scale route used between screens.
class FadeScaleRoute<T> extends PageRouteBuilder<T> {
  FadeScaleRoute({required Widget page})
      : super(
          transitionDuration: const Duration(milliseconds: 650),
          reverseTransitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween(begin: 1.06, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        );
}
