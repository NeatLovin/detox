import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The logo: a D made of days, today in blue.
class DetoxMark extends StatelessWidget {
  const DetoxMark({super.key, this.size = 76});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size * 0.71, size),
        painter: _MarkPainter(ink: c.ink, today: c.sport),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.ink, required this.today});

  final Color ink;
  final Color today;

  static const _cells = [(0, 0), (1, 0), (0, 1), (2, 1), (0, 2), (2, 2), (0, 3), (1, 3)];

  @override
  void paint(Canvas canvas, Size size) {
    // 4 rows of 21 with gaps of 4: 96 units high.
    final k = size.height / 96;
    for (final cell in _cells) {
      final rect = Rect.fromLTWH(cell.$1 * 25 * k, cell.$2 * 25 * k, 21 * k, 21 * k);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(5 * k)),
        Paint()..color = cell == (2, 2) ? today : ink,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.ink != ink || old.today != today;
}
