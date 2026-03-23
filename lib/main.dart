import 'package:flutter/material.dart';
import 'core/audio_recorder_service.dart';
import 'ui/visualizer_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Audio Visualizer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _recorderService = AudioRecorderService();
  bool _isRecording = false;

  Future<void> _toggle() async {
    if (_isRecording) {
      await _recorderService.stop();
      setState(() => _isRecording = false);
    } else {
      final granted = await _recorderService.requestPermission();
      if (!granted) return;
      await _recorderService.start();
      setState(() => _isRecording = true);
    }
  }

  @override
  void dispose() {
    _recorderService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 可视化区域
            Container(
              width: double.infinity,
              height: 80,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C2E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AudioVisualizerWidget(
                  recorderService: _recorderService,
                  barColor: const Color(0xFFFF3B30),
                ),
              ),
            ),
            const SizedBox(height: 40),
            // 录音按钮
            GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? const Color(0xFFFF3B30)
                      : const Color(0xFF3A3A3C),
                ),
                child: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
