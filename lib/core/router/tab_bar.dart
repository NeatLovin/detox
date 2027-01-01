import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum TabIcon { day, calendar, group }

/// The three tabs of the app: an icon, filled when selected, and its name.
class DetoxTabBar extends StatelessWidget {
  const DetoxTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<(TabIcon, String)> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.ground,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, (icon, label)) in tabs.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  child: InkResponse(
                    onTap: () => onSelected(i),
                    radius: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomPaint(
                            size: const Size.square(22),
                            painter: _TabIconPainter(
                              icon,
                              color: i == selected ? c.ink : c.muted,
                              filled: i == selected,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            label,
                            maxLines: 1,
                            style: text.labelSmall?.copyWith(
                              color: i == selected ? c.ink : c.muted,
                              fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Drawn on a 22 × 22 grid, in the shapes of the calendar.
class _TabIconPainter extends CustomPainter {
  const _TabIconPainter(this.icon, {required this.color, required this.filled});

  final TabIcon icon;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 22);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    void square(double x, double y, double side, double radius) {
      final shape = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, side, side),
        Radius.circular(radius),
      );
      if (filled) canvas.drawRRect(shape, fill);
      canvas.drawRRect(shape, stroke);
    }

    switch (icon) {
      case TabIcon.day:
        square(3.5, 3.5, 15, 4);
      case TabIcon.calendar:
        square(3, 3, 6.5, 2);
        square(12.5, 3, 6.5, 2);
        square(3, 12.5, 6.5, 2);
        square(12.5, 12.5, 6.5, 2);
      case TabIcon.group:
        if (filled) canvas.drawCircle(const Offset(8, 7.5), 3.5, fill);
        canvas.drawCircle(const Offset(8, 7.5), 3.5, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(2, 18.5)
            ..cubicTo(2.4, 15.1, 4.8, 13.3, 8, 13.3)
            ..cubicTo(11.2, 13.3, 13.6, 15.1, 14, 18.5),
          stroke,
        );
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(14, 7.5), radius: 3.5),
          -1.2,
          2.4,
          false,
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(16.5, 13.7)
            ..cubicTo(18.5, 14.4, 19.7, 16, 20, 18.5),
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(_TabIconPainter old) =>
      old.icon != icon || old.color != color || old.filled != filled;
}
