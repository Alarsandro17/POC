import 'package:flutter/material.dart';
import '../models/detection.dart';

class DetectionPainter extends CustomPainter {
  final List<Detection> detections;
  final double scaleX;
  final double scaleY;

  DetectionPainter({
    required this.detections,
    required this.scaleX,
    required this.scaleY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final boxPaint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..color = Colors.redAccent;

    for (final d in detections) {
      if (d.bbox.length < 4) continue;

      final x1 = d.bbox[0] * scaleX;
      final y1 = d.bbox[1] * scaleY;
      final x2 = d.bbox[2] * scaleX;
      final y2 = d.bbox[3] * scaleY;

      final rect = Rect.fromLTRB(x1, y1, x2, y2);
      canvas.drawRect(rect, boxPaint);

      final textSpan = TextSpan(
        text: "${d.label} ${(d.score * 100).toStringAsFixed(1)}%",
        style: const TextStyle(
          color: Colors.redAccent,
          fontSize: 12,
          backgroundColor: Colors.black87,
        ),
      );

      final tp = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);

      tp.paint(canvas, Offset(x1, (y1 - 16).clamp(0, size.height)));
    }
  }

  @override
  bool shouldRepaint(covariant DetectionPainter oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.scaleX != scaleX ||
        oldDelegate.scaleY != scaleY;
  }
}
