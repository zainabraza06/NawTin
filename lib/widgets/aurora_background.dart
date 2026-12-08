import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// The plain app background shared by every screen.
class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key, required this.child, this.prefs = const MotionPrefs()});

  final Widget child;
  final MotionPrefs prefs;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.tokens.bgTop,
        child: SizedBox.expand(child: child),
      );
}
