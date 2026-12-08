import 'package:flutter/material.dart';

import '../core/engine/engine.dart';
import '../theme/tokens.dart';

/// One announcement to show: a call plus its copy.
@immutable
class BannerItem {
  const BannerItem(this.call, this.label, this.subtitle, {this.ready = false});
  final Call call;
  final String label;
  final String subtitle;

  /// Begi/treghi formed during placement ("ready", cannot swing yet).
  final bool ready;
}

/// The banners a played move triggers, in order (Machyas first, then the
/// begi/treghi it created). PHUTAS is separate: the player presses it.
List<BannerItem> bannersFor(MoveResult r) {
  final items = <BannerItem>[];
  if (r.isMachyas) {
    items.add(const BannerItem(Call.machyas, 'MACHYAS!', 'Line made. Eat one.'));
  }
  final swing = r.announcedSwing;
  if (swing != null) {
    final t = swing.call == Call.treghi;
    if (swing.readyOnly) {
      items.add(BannerItem(
        swing.call,
        t ? 'TREGHI READY' : 'BEGI READY',
        'It can swing once movement starts.',
        ready: true,
      ));
    } else {
      items.add(BannerItem(
        swing.call,
        t ? 'TREGHI!' : 'BEGI!',
        t ? 'Triple mill. Swing through all three.' : 'Double mill. Swing and eat again.',
      ));
    }
  }
  return items;
}

const BannerItem phutasBanner =
    BannerItem(Call.phutas, 'PHUTAS!', 'A line is one move from done.');

/// Plays a list of [BannerItem]s one after another. Restarts whenever
/// [serial] changes. Never intercepts touches.
class CallBannerOverlay extends StatefulWidget {
  const CallBannerOverlay({super.key, required this.items, required this.serial});

  final List<BannerItem> items;
  final int serial;

  @override
  State<CallBannerOverlay> createState() => _CallBannerOverlayState();
}

class _CallBannerOverlayState extends State<CallBannerOverlay>
    with SingleTickerProviderStateMixin {
  static const double _each = 1.5; // seconds a banner stays
  static const double _gap = 1.0; // seconds between banner starts

  late final AnimationController _c = AnimationController(vsync: this);
  List<BannerItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _items = const []);
    });
  }

  @override
  void didUpdateWidget(CallBannerOverlay old) {
    super.didUpdateWidget(old);
    if (widget.serial != old.serial && widget.items.isNotEmpty) {
      _items = widget.items;
      final total = _gap * (_items.length - 1) + _each;
      _c.duration = Duration(milliseconds: (total * 1000).round());
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final elapsed = _c.value * (_c.duration!.inMilliseconds / 1000);
          return Stack(
            fit: StackFit.expand,
            children: [
              for (var i = 0; i < _items.length; i++)
                _Banner(item: _items[i], t: ((elapsed - i * _gap) / _each)),
            ],
          );
        },
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.item, required this.t});
  final BannerItem item;

  /// 0..1 across the banner's lifetime (outside that range it is hidden).
  final double t;

  @override
  Widget build(BuildContext context) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final tk = context.tokens;
    final call = item.call;
    final big = call == Call.treghi;

    final color = switch (call) {
      Call.phutas => tk.lime,
      Call.machyas => tk.goldGlow,
      Call.begi => tk.aqua,
      Call.treghi => tk.coral,
    };

    final inT = (t / 0.2).clamp(0.0, 1.0);
    final outT = ((t - 0.8) / 0.2).clamp(0.0, 1.0);
    final size = big ? 36.0 : NawTinTokens.scaleL + 2;

    return Center(
      child: Opacity(
        opacity: ((1 - outT) * inT).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.9 + 0.1 * Curves.easeOutCubic.transform(inT),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: tk.bgMid.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(tk.radiusL),
              border: Border.all(color: color, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(item.label, style: tk.display(size, color: color)),
                ),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  textAlign: TextAlign.center,
                  style: tk.body(NawTinTokens.scaleXS, color: tk.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
