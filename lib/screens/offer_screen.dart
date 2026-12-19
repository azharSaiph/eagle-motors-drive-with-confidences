import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/brand.dart';

/// Special offer: confetti rain, 20% OFF seal spins in and keeps a slow
/// wobble, the car Hero-flies in from the home screen, animated countdown
/// in the validity card and a bouncy favourite heart.
class OfferScreen extends StatefulWidget {
  const OfferScreen({super.key});

  @override
  State<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends State<OfferScreen> with TickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  late final AnimationController _wobble =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);

  static final DateTime _validUntil = DateTime(2027, 1, 31, 23, 59);
  bool _liked = false;

  @override
  void dispose() {
    _intro.dispose();
    _wobble.dispose();
    super.dispose();
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: EagleColors.maroon,
        behavior: SnackBarBehavior.floating,
      ));

  @override
  Widget build(BuildContext context) {
    final sealIn = CurvedAnimation(parent: _intro, curve: const Interval(.15, .6, curve: Curves.elasticOut));

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Container(
          height: 560,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [EagleColors.blush, Colors.white],
            ),
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 520,
          child: ConfettiLayer(colors: [EagleColors.coral, EagleColors.maroon, Color(0xFFF5B3B2)]),
        ),
        const Positioned(left: 0, right: 0, bottom: 0, child: CoralSwoosh(fill: EagleColors.maroon)),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
              child: Row(children: [
                _CircleButton(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Icon(Icons.arrow_back_rounded, color: EagleColors.slate),
                ),
                const Spacer(),
                _CircleButton(
                  onTap: () => setState(() => _liked = !_liked),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (c, a) => ScaleTransition(
                      scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                      child: c,
                    ),
                    child: Icon(
                      _liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      key: ValueKey(_liked),
                      color: EagleColors.coral,
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                physics: const BouncingScrollPhysics(),
                children: [
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 170,
                    child: Stack(clipBehavior: Clip.none, children: [
                      StaggeredEntrance(
                        controller: _intro,
                        begin: 0,
                        end: .35,
                        offset: const Offset(-.3, 0),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const _LimitedBadge(),
                          const SizedBox(height: 14),
                          Text('Special Offer', style: EagleText.display(30)),
                          const SizedBox(height: 8),
                          Text.rich(TextSpan(
                            style: EagleText.body(16, color: EagleColors.muted),
                            children: [
                              const TextSpan(text: 'Book now and get\n'),
                              TextSpan(
                                text: '20% OFF',
                                style: EagleText.body(16, color: EagleColors.maroon, weight: FontWeight.w700),
                              ),
                              const TextSpan(text: ' on all packages'),
                            ],
                          )),
                        ]),
                      ),
                      Positioned(
                        right: -50,
                        top: -4,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([sealIn, _wobble]),
                          builder: (_, child) {
                            final spin = (1 - _intro.value.clamp(0.0, .6) / .6) * math.pi * 1.5;
                            final wobble = math.sin(_wobble.value * math.pi) * .06;
                            return Transform.rotate(
                              angle: -0.2 - spin + wobble,
                              child: Transform.scale(scale: sealIn.value, child: child),
                            );
                          },
                          child: const _DiscountSeal(),
                        ),
                      ),
                    ]),
                  ),
                  // Car: Hero from home screen + continuous float
                  SizedBox(
                    height: 230,
                    child: Stack(alignment: Alignment.center, children: [
                      Positioned(
                        bottom: 20,
                        left: 30,
                        right: 30,
                        child: Container(
                          height: 26,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.all(Radius.elliptical(300, 26)),
                            gradient: RadialGradient(colors: [
                              Colors.black.withValues(alpha: .25),
                              Colors.black.withValues(alpha: 0),
                            ]),
                          ),
                        ),
                      ),
                      FloatingWidget(
                        amplitude: 6,
                        child: Hero(tag: 'featured-car', child: Image.asset(EagleAssets.carRear)),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  StaggeredEntrance(
                    controller: _intro,
                    begin: .45,
                    end: .75,
                    child: _ValidityCard(validUntil: _validUntil),
                  ),
                  const SizedBox(height: 20),
                  StaggeredEntrance(
                    controller: _intro,
                    begin: .55,
                    end: .85,
                    child: EaglePrimaryButton(
                      label: 'Book Now',
                      onTap: () => _toast('Code EAGLE20 applied — 20% off your booking!'),
                    ),
                  ),
                  const SizedBox(height: 28),
                  StaggeredEntrance(
                    controller: _intro,
                    begin: .65,
                    end: .95,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Share Offer', style: EagleText.display(20)),
                      const SizedBox(height: 4),
                      Text('Share this offer with your friends',
                          style: EagleText.body(14, color: EagleColors.muted)),
                      const SizedBox(height: 16),
                      PressableScale(
                        onTap: () => _toast('Share sheet coming soon'),
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(27),
                            border: Border.all(color: EagleColors.maroon.withValues(alpha: .25), width: 1.5),
                          ),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.share_outlined, color: EagleColors.maroon, size: 20),
                            const SizedBox(width: 10),
                            Text('Share Now',
                                style: EagleText.body(16, color: EagleColors.maroon, weight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableScale(
        onTap: onTap,
        scale: .88,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Center(child: child),
        ),
      );
}

/// "Limited Time" pill whose clock icon ticks around.
class _LimitedBadge extends StatefulWidget {
  const _LimitedBadge();

  @override
  State<_LimitedBadge> createState() => _LimitedBadgeState();
}

class _LimitedBadgeState extends State<_LimitedBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: EagleColors.coral.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        RotationTransition(
          turns: _c,
          child: const Icon(Icons.timelapse_rounded, size: 16, color: EagleColors.coralDark),
        ),
        const SizedBox(width: 7),
        Text('Limited Time', style: EagleText.body(14, color: EagleColors.coralDark, weight: FontWeight.w600)),
      ]),
    );
  }
}

class _DiscountSeal extends StatelessWidget {
  const _DiscountSeal();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 136,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 5),
        gradient: const RadialGradient(
          center: Alignment(-.3, -.4),
          colors: [EagleColors.maroonGlow, EagleColors.maroon, EagleColors.maroonDeep],
          stops: [0, .55, 1],
        ),
        boxShadow: [
          BoxShadow(color: EagleColors.maroon.withValues(alpha: .35), blurRadius: 30, offset: const Offset(0, 14)),
          const BoxShadow(color: EagleColors.coral, spreadRadius: 7),
        ],
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('20', style: EagleText.display(40, color: Colors.white).copyWith(height: 1)),
          Text('%', style: EagleText.display(21, color: Colors.white)),
        ]),
        Text('OFF', style: EagleText.display(23, color: EagleColors.coral).copyWith(letterSpacing: 2, height: 1)),
      ]),
    );
  }
}

/// Validity card with a live countdown to the offer end and a promo code
/// that flips to "COPIED" when tapped.
class _ValidityCard extends StatefulWidget {
  const _ValidityCard({required this.validUntil});
  final DateTime validUntil;

  @override
  State<_ValidityCard> createState() => _ValidityCardState();
}

class _ValidityCardState extends State<_ValidityCard> with SingleTickerProviderStateMixin {
  late final AnimationController _tick =
      AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  bool _copied = false;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.validUntil;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: const Color(0xFFF7F4F2), borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.calendar_month_outlined, color: EagleColors.maroon),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Offer Valid Until', style: EagleText.body(13, color: EagleColors.muted)),
            Text('${_months[d.month - 1]} ${d.day}, ${d.year}',
                style: EagleText.body(18, weight: FontWeight.w600)),
            AnimatedBuilder(
              animation: _tick,
              builder: (_, __) {
                final left = d.difference(DateTime.now());
                final txt = left.isNegative
                    ? 'Offer ended'
                    : '${left.inDays}d ${left.inHours % 24}h ${left.inMinutes % 60}m ${left.inSeconds % 60}s left';
                return Text(txt, style: EagleText.body(12, color: EagleColors.coralDark, weight: FontWeight.w600));
              },
            ),
          ]),
        ),
        PressableScale(
          onTap: () {
            setState(() => _copied = true);
            Future<void>.delayed(const Duration(seconds: 2), () {
              if (mounted) setState(() => _copied = false);
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: _copied ? EagleColors.coral : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EagleColors.coral, width: 1.5),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                _copied ? 'COPIED' : 'EAGLE20',
                key: ValueKey(_copied),
                style: EagleText.display(13, color: _copied ? Colors.white : EagleColors.coral)
                    .copyWith(letterSpacing: 1),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
