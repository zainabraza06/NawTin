import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Draws one flat token. Shared by the board, the player cards and the
/// captured-token icons so every token looks identical.
///
/// Colour-blind safe: seat 0 carries a hollow circle, seat 1 a diamond.
void paintToken(
  Canvas canvas,
  Offset center,
  double r, {
  required int seat,
  required NawTinTokens tk,
  double alpha = 1,
  double scale = 1,
  double squashX = 1,
  double squashY = 1,
  bool symbol = true,
}) {
  if (alpha <= 0) return;
  final base = tk.seatColor(seat);

  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(scale * squashX, scale * squashY);

  canvas.drawCircle(Offset.zero, r, Paint()..color = base.withValues(alpha: alpha));
  canvas.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r * 0.1)
      ..color = Color.lerp(base, Colors.black, 0.3)!.withValues(alpha: alpha),
  );

  if (symbol) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, r * 0.13)
      ..strokeJoin = StrokeJoin.round
      ..color = tk.ink.withValues(alpha: 0.7 * alpha);
    if (seat == 0) {
      canvas.drawCircle(Offset.zero, r * 0.34, p);
    } else {
      final d = r * 0.42;
      canvas.drawPath(
        Path()
          ..moveTo(0, -d)
          ..lineTo(d, 0)
          ..lineTo(0, d)
          ..lineTo(-d, 0)
          ..close(),
        p,
      );
    }
  }
  canvas.restore();
}

/// Small token icon for cards and counters.
class TokenIcon extends StatelessWidget {
  const TokenIcon({super.key, required this.seat, this.size = 24});

  final int seat;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tk = context.tokens;
    return CustomPaint(
      size: Size.square(size),
      painter: _TokenIconPainter(seat, tk),
    );
  }
}

class _TokenIconPainter extends CustomPainter {
  _TokenIconPainter(this.seat, this.tk);
  final int seat;
  final NawTinTokens tk;

  @override
  void paint(Canvas canvas, Size size) {
    paintToken(canvas, size.center(Offset.zero), size.width * 0.38, seat: seat, tk: tk);
  }

  @override
  bool shouldRepaint(_TokenIconPainter old) => old.seat != seat;
}
