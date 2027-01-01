import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The data marks, the same everywhere: a square for something done, a disc
/// for a relapse, a ring for a craving resisted.
class SquareMark extends StatelessWidget {
  const SquareMark({super.key, required this.color, this.size = 12});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * 0.25)),
    ),
  );
}

class DotMark extends StatelessWidget {
  const DotMark({super.key, required this.color, this.size = 12, this.hollow = false});

  final Color color;
  final double size;
  final bool hollow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hollow ? null : color,
        border: hollow ? Border.all(color: color, width: size * 0.16) : null,
      ),
    ),
  );
}

/// First letter of a player, on ink for oneself.
class InitialAvatar extends StatelessWidget {
  const InitialAvatar({super.key, required this.name, this.isMe = false, this.size = 36});

  final String name;
  final bool isMe;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final letter = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: isMe ? c.ink : c.day),
        child: Text(
          letter,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: size * 0.42,
            height: 1,
            fontWeight: FontWeight.w600,
            color: isMe ? c.onInk : c.ink,
          ),
        ),
      ),
    );
  }
}
