import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioService {
  static final AudioService instance = AudioService._();
  AudioService._();

  final AudioPlayer player = AudioPlayer();
  final AudioRecorder recorder = AudioRecorder();
  String? lastRecordingPath;
  bool isRecording = false;

  Future<void> play(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      await player.stop();
      if (path.startsWith('http')) {
        await player.setUrl(path);
      } else {
        await player.setAsset('assets/audio/$path');
      }
      await player.play();
    } catch (_) {}
  }

  Future<void> playFile(String? path) async {
    if (path == null) return;
    try {
      await player.stop();
      await player.setFilePath(path);
      await player.play();
    } catch (_) {}
  }

  Future<bool> startRecording() async {
    try {
      if (!await recorder.hasPermission()) return false;
      final dir = await getTemporaryDirectory();
      final p = '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await recorder.start(const RecordConfig(), path: p);
      isRecording = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final p = await recorder.stop();
      isRecording = false;
      lastRecordingPath = p;
      return p;
    } catch (_) {
      isRecording = false;
      return null;
    }
  }

  Future<void> stop() async {
    try {
      await player.stop();
    } catch (_) {}
  }

  void disposeAll() {
    player.dispose();
    recorder.dispose();
  }
}
