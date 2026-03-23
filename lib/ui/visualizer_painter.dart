import 'package:flutter/material.dart';
import '../models/audio_bar_data.dart';

const double barWidth = 4.0;
const double barGap = 6.0;

class VisualizerPainter extends CustomPainter {
  final List<double> barHeights;
  final double scrollOffset;
  final Color barColor;

  VisualizerPainter({
    required this.barHeights,
    this.scrollOffset = 0.0,
    this.barColor = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (barHeights.isEmpty) return;

    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    final centerY = size.height / 2;
    final step = barWidth + barGap;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    // 向左平移实现滚动效果
    canvas.translate(-scrollOffset, 0);

    for (int i = 0; i < barHeights.length; i++) {
      final h = barHeights[i].clamp(minBarHeight, maxBarHeight);
      // 从右侧开始排列: 最后一个元素在最右边
      final x = size.width - (barHeights.length - i) * step + barGap;
      final y = centerY - h / 2;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, h),
        const Radius.circular(2.0),
      );
      canvas.drawRRect(rect, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(VisualizerPainter oldDelegate) {
    return oldDelegate.barHeights != barHeights ||
        oldDelegate.scrollOffset != scrollOffset;
  }
}
