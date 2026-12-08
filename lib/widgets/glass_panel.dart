import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A solid surface with a thin border. [glow] tints the border (used for the
/// active player).
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius,
    this.glow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? radius;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final tk = context.tokens;
    final r = BorderRadius.circular(radius ?? tk.radiusL);
    // Material so list tiles and ink effects inside a panel paint on it
    return Material(
      color: tk.glassFill,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(color: glow ?? tk.glassBorder, width: glow == null ? 1 : 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}
