import 'dart:math';

import 'package:flutter/material.dart';

import '../../../domain/entities/ledger_entry_entity.dart';
import '../theme/theme.dart';

/// A painted egg. Each [EggType] has its own shell, so the type can be told
/// without reading. With no type it is the app's mark, an egg with its yolk
/// showing.
class EggPicture extends StatelessWidget {
  const EggPicture({required this.height, this.type, super.key});

  static const _widthRatio = 0.78;

  final double height;
  final EggType? type;

  @override
  Widget build(BuildContext context) {
    final egg = context.color.egg;
    final shell = switch (type) {
      .hen => egg.hen,
      .duck => egg.duck,
      .other || null => egg.other,
    };

    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(height * _widthRatio, height),
        painter: _EggPainter(
          shell: shell,
          outline: egg.speckle,
          yolk: type == null ? egg.yolk : null,
          hasSpeckles: type == .other,
        ),
      ),
    );
  }
}

class _EggPainter extends CustomPainter {
  const _EggPainter({
    required this.shell,
    required this.outline,
    required this.yolk,
    required this.hasSpeckles,
  });

  static const _speckles = [
    Offset(0.34, 0.36),
    Offset(0.62, 0.28),
    Offset(0.5, 0.54),
    Offset(0.74, 0.58),
    Offset(0.28, 0.7),
    Offset(0.56, 0.8),
  ];

  final Color shell;
  final Color outline;
  final Color? yolk;
  final bool hasSpeckles;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final stroke = max(1.0, height * 0.03);
    final egg = Path()
      ..moveTo(width / 2, 0)
      ..cubicTo(width * 0.8, 0, width, height * 0.36, width, height * 0.62)
      ..cubicTo(width, height * 0.87, width * 0.78, height, width / 2, height)
      ..cubicTo(width * 0.22, height, 0, height * 0.87, 0, height * 0.62)
      ..cubicTo(0, height * 0.36, width * 0.2, 0, width / 2, 0)
      ..close();

    canvas.drawPath(egg, Paint()..color = shell);
    if (yolk case final yolk?) {
      canvas.drawCircle(
        Offset(width / 2, height * 0.62),
        width * 0.29,
        Paint()..color = yolk,
      );
    }
    if (hasSpeckles) {
      for (final spot in _speckles) {
        canvas.drawCircle(
          Offset(spot.dx * width, spot.dy * height),
          height * 0.04,
          Paint()..color = outline,
        );
      }
    }
    canvas.drawPath(
      egg,
      Paint()
        ..color = outline.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_EggPainter old) {
    return old.shell != shell ||
        old.yolk != yolk ||
        old.hasSpeckles != hasSpeckles;
  }
}
