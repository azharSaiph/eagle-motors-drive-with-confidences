import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/animations.dart';
import '../widgets/brand.dart';
import 'offer_screen.dart';

class _Feature {
  const _Feature(this.icon, this.label);
  final IconData icon;
  final String label;
}

const _features = [
  _Feature(Icons.diamond_outlined, 'Premium Fleet'),
  _Feature(Icons.headset_mic_outlined, 'Professional\nChauffeurs'),
  _Feature(Icons.verified_user_outlined, 'Safe & Reliable'),
  _Feature(Icons.schedule_rounded, '24/7 Support'),
];

class _Service {
  const _Service(this.image, this.label, this.align);
  final String image, label;
  final Alignment align;
}

const _services = [
  _Service(EagleAssets.wedding, 'Weddings', Alignment.center),
  _Service(EagleAssets.graduation, 'Graduation', Alignment(0, -.3)),
  _Service(EagleAssets.vipEvent, 'VIP Events', Alignment.center),
];

/// Home: staggered sections, car drives in from the left, feature cards
/// pop in, service tiles zoom on press and Hero into the offer screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _openOffer() => Navigator.of(context).push(FadeScaleRoute(page: const OfferScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EagleColors.surface,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              physics: const BouncingScrollPhysics(),
              children: [
                StaggeredEntrance(
                  controller: _c,
                  begin: 0,
                  end: .3,
                  offset: const Offset(0, -.4),
                  child: Row(children: [
                    const EagleMiniLockup(),
                    const Spacer(),
                    _BellButton(),
                  ]),
                ),
                const SizedBox(height: 22),
                StaggeredEntrance(
                  controller: _c,
                  begin: .08,
                  end: .38,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Car Rental', style: EagleText.display(30)),
                    Text('for Every Occasion', style: EagleText.display(30, color: EagleColors.maroon)),
                    const SizedBox(height: 8),
                    Text('Make every special moment unforgettable',
                        style: EagleText.body(15, color: EagleColors.muted)),
                  ]),
                ),
                const SizedBox(height: 18),
                _HeroCarCard(controller: _c, onTap: _openOffer),
                const SizedBox(height: 18),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _features.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 96,
                  ),
                  itemBuilder: (_, i) => StaggeredEntrance(
                    controller: _c,
                    begin: .35 + i * .07,
                    end: .65 + i * .07,
                    scaleFrom: .8,
                    offset: const Offset(0, .3),
                    child: _FeatureCard(feature: _features[i]),
                  ),
                ),
                const SizedBox(height: 24),
                StaggeredEntrance(
                  controller: _c,
                  begin: .55,
                  end: .8,
                  child: Row(children: [
                    Text('Our Services', style: EagleText.display(21)),
                    const Spacer(),
                    Text('See all', style: EagleText.body(13, color: EagleColors.coral, weight: FontWeight.w600)),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < _services.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: StaggeredEntrance(
                          controller: _c,
                          begin: .6 + i * .08,
                          end: .9 + i * .03,
                          offset: const Offset(.5, 0),
                          child: _ServiceTile(service: _services[i], onTap: _openOffer),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          StaggeredEntrance(
            controller: _c,
            begin: .75,
            end: 1,
            offset: const Offset(0, 1),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: EaglePrimaryButton(label: 'Book Now', onTap: _openOffer),
            ),
          ),
        ]),
      ),
    );
  }
}

class _BellButton extends StatefulWidget {
  @override
  State<_BellButton> createState() => _BellButtonState();
}

class _BellButtonState extends State<_BellButton> with SingleTickerProviderStateMixin {
  late final AnimationController _ring =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) _ring.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: () => _ring.forward(from: 0),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: Color(0xFFF6F2F0), shape: BoxShape.circle),
        child: Stack(alignment: Alignment.center, children: [
          AnimatedBuilder(
            animation: _ring,
            builder: (_, child) {
              // damped wiggle
              final t = _ring.value;
              final angle = (1 - t) * .5 * (t * 30).remainder(2) * ((t * 30).floor().isEven ? 1 : -1);
              return Transform.rotate(angle: angle * .5, alignment: Alignment.topCenter, child: child);
            },
            child: const Icon(Icons.notifications_none_rounded, color: EagleColors.maroon),
          ),
          Positioned(
            top: 11,
            right: 12,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: EagleColors.coral, shape: BoxShape.circle),
            ),
          ),
        ]),
      ),
    );
  }
}

class _HeroCarCard extends StatelessWidget {
  const _HeroCarCard({required this.controller, required this.onTap});
  final AnimationController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final drive = CurvedAnimation(parent: controller, curve: const Interval(.15, .6, curve: Curves.easeOutCubic));
    return StaggeredEntrance(
      controller: controller,
      begin: .1,
      end: .4,
      scaleFrom: .95,
      child: PressableScale(
        onTap: onTap,
        scale: .97,
        child: Container(
          height: 196,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [EagleColors.blush, Color(0xFFF2E3E3)],
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Positioned(
              right: -60,
              top: -80,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: EagleColors.coral.withValues(alpha: .12), width: 34),
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration:
                    BoxDecoration(color: EagleColors.maroon, borderRadius: BorderRadius.circular(12)),
                child: Text('SHOWROOM FLEET',
                    style: EagleText.body(11, color: Colors.white, weight: FontWeight.w600)
                        .copyWith(letterSpacing: .5)),
              ),
            ),
            // car drives in from the left
            Positioned.fill(
              top: 30,
              child: AnimatedBuilder(
                animation: drive,
                builder: (_, child) => FractionalTranslation(
                  translation: Offset(-1.1 * (1 - drive.value), 0),
                  child: child,
                ),
                child: Hero(
                  tag: 'featured-car',
                  child: Image.asset(EagleAssets.carSide, fit: BoxFit.contain),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});
  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: EagleColors.maroon.withValues(alpha: .08), blurRadius: 16, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: EagleColors.maroon.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, color: EagleColors.maroon, size: 21),
          ),
          const SizedBox(height: 7),
          Text(feature.label,
              textAlign: TextAlign.center,
              style: EagleText.body(13.5, weight: FontWeight.w500).copyWith(height: 1.2)),
        ]),
      ),
    );
  }
}

class _ServiceTile extends StatefulWidget {
  const _ServiceTile({required this.service, required this.onTap});
  final _Service service;
  final VoidCallback onTap;

  @override
  State<_ServiceTile> createState() => _ServiceTileState();
}

class _ServiceTileState extends State<_ServiceTile> {
  bool _hot = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _hot = true),
      onTapCancel: () => setState(() => _hot = false),
      onTapUp: (_) => setState(() => _hot = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: EagleColors.maroon.withValues(alpha: _hot ? .22 : .08),
              blurRadius: _hot ? 22 : 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          SizedBox(
            height: 100,
            width: double.infinity,
            child: ClipRect(
              child: AnimatedScale(
                scale: _hot ? 1.12 : 1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                child: Image.asset(widget.service.image, fit: BoxFit.cover, alignment: widget.service.align),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(widget.service.label, style: EagleText.body(13.5, weight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}
