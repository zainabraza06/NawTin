import 'package:flutter/material.dart';

/// A display headline in a single colour (the first of [colors]).
class GlowText extends StatelessWidget {
  const GlowText(
    this.text, {
    super.key,
    required this.style,
    required this.colors,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final List<Color> colors;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: textAlign, style: style.copyWith(color: colors.first));
}
