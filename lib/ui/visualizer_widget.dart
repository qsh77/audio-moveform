import 'dart:async';
import 'package:flutter/material.dart';
import '../core/audio_recorder_service.dart';
import '../models/audio_bar_data.dart';
import 'visualizer_painter.dart';

class AudioVisualizerWidget extends StatefulWidget {
  final AudioRecorderService recorderService;
  final Color barColor;

  const AudioVisualizerWidget({
    super.key,
    required this.recorderService,
    this.barColor = Colors.white,
  });

  @override
  State<AudioVisualizerWidget> createState() => _AudioVisualizerWidgetState();
}

class _AudioVisualizerWidgetState extends State<AudioVisualizerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scrollAnim;
  final List<double> _barHeights = [];
  StreamSubscription<double>? _ampSub;
  double _lastSmoothed = minBarHeight;
  int _maxBars = 0;
  final double _step = barWidth + barGap;

  @override
  void initState() {
    super.initState();
    _scrollAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    );

    _ampSub = widget.recorderService.amplitudeStream.listen(_onAmplitude);
  }

  void _onAmplitude(double db) {
    final rawHeight = dbToHeight(db);
    final smoothed = emaSmooth(rawHeight, _lastSmoothed);
    _lastSmoothed = smoothed;

    setState(() {
      _barHeights.add(smoothed);
      // 多保留一个用于滚动动画
      while (_barHeights.length > _maxBars + 1) {
        _barHeights.removeAt(0);
      }
    });

    // 启动向左滚动动画
    _scrollAnim.forward(from: 0.0);
  }

  @override
  void dispose() {
    _ampSub?.cancel();
    _scrollAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _maxBars = (constraints.maxWidth / _step).floor();

        return AnimatedBuilder(
          animation: _scrollAnim,
          builder: (context, _) {
            // 只有队列超出可见范围时才产生偏移
            final overflow = _barHeights.length > _maxBars;
            final offset = overflow ? _scrollAnim.value * _step : 0.0;

            return CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: VisualizerPainter(
                barHeights: List.of(_barHeights),
                scrollOffset: offset,
                barColor: widget.barColor,
              ),
            );
          },
        );
      },
    );
  }
}
