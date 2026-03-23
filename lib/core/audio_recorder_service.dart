import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();
  StreamSubscription<Amplitude>? _ampSub;
  final StreamController<double> _dbController = StreamController<double>.broadcast();

  /// 实时 dB 值流
  Stream<double> get amplitudeStream => _dbController.stream;

  /// 使用 record 插件自带的权限请求（macOS 兼容性更好）
  Future<bool> requestPermission() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      debugPrint('[AudioService] hasPermission: $hasPermission');
      return hasPermission;
    } catch (e) {
      debugPrint('[AudioService] permission error: $e');
      return false;
    }
  }

  /// 开始录音并监听振幅
  Future<void> start() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = p.join(dir.path, 'audio_vis_${DateTime.now().millisecondsSinceEpoch}.m4a');
      debugPrint('[AudioService] starting recording to: $path');

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          numChannels: 1,
        ),
        path: path,
      );

      debugPrint('[AudioService] recording started');

      // 每 50ms 采样一次振幅
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 50))
          .listen((amp) {
        _dbController.add(amp.current);
      });
    } catch (e) {
      debugPrint('[AudioService] start error: $e');
    }
  }

  /// 停止录音
  Future<void> stop() async {
    _ampSub?.cancel();
    _ampSub = null;
    await _recorder.stop();
    debugPrint('[AudioService] stopped');
  }

  void dispose() {
    _ampSub?.cancel();
    _dbController.close();
    _recorder.dispose();
  }
}
