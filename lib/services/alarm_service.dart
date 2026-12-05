import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  bool get isRinging => _isPlaying;

  Future<void> init() async {
    await _player.setReleaseMode(ReleaseMode.loop);
  }

  /// Start playing loud alarm tone
  Future<void> startAlarmTone() async {
    try {
      if (_isPlaying) return;
      _isPlaying = true;
      await _player.setVolume(1.0);
      await _player.setReleaseMode(ReleaseMode.loop);
      
      // Play a crisp standard wake-up beep sequence
      final bytes = _generateBeepWav();
      await _player.play(BytesSource(bytes));
    } catch (e) {
      print('Alarm audio error: $e');
    }
  }

  /// Stop playing alarm tone
  Future<void> stopAlarmTone() async {
    try {
      _isPlaying = false;
      await _player.stop();
    } catch (e) {
      print('Stop alarm error: $e');
    }
  }

  Future<void> saveAlarmTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('alarm_hour', hour);
    await prefs.setInt('alarm_minute', minute);
    await prefs.setBool('alarm_enabled', true);
  }

  Future<Map<String, dynamic>> getAlarmSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hour': prefs.getInt('alarm_hour') ?? 6,
      'minute': prefs.getInt('alarm_minute') ?? 30,
      'enabled': prefs.getBool('alarm_enabled') ?? false,
    };
  }

  /// Generate a valid 440Hz / 880Hz alert beeping WAV file in pure byte memory (100% offline & free!)
  Uint8List _generateBeepWav() {
    const sampleRate = 8000;
    const durationSeconds = 1.0;
    const numSamples = (sampleRate * durationSeconds);
    const int byteRate = sampleRate * 1; // 8-bit mono

    final buffer = BytesBuilder();
    // RIFF header
    buffer.add([0x52, 0x49, 0x46, 0x46]); // 'RIFF'
    final fileSize = 36 + numSamples.toInt();
    buffer.add([fileSize & 0xFF, (fileSize >> 8) & 0xFF, (fileSize >> 16) & 0xFF, (fileSize >> 24) & 0xFF]);
    buffer.add([0x57, 0x41, 0x56, 0x45]); // 'WAVE'

    // fmt chunk
    buffer.add([0x66, 0x6D, 0x74, 0x20]); // 'fmt '
    buffer.add([16, 0, 0, 0]); // chunk size (16 for PCM)
    buffer.add([1, 0]); // Audio format (1 = PCM)
    buffer.add([1, 0]); // Channels (1 = mono)
    buffer.add([sampleRate & 0xFF, (sampleRate >> 8) & 0xFF, (sampleRate >> 16) & 0xFF, (sampleRate >> 24) & 0xFF]);
    buffer.add([byteRate & 0xFF, (byteRate >> 8) & 0xFF, (byteRate >> 16) & 0xFF, (byteRate >> 24) & 0xFF]);
    buffer.add([1, 0]); // Block align
    buffer.add([8, 0]); // Bits per sample (8-bit)

    // data chunk
    buffer.add([0x64, 0x61, 0x74, 0x61]); // 'data'
    buffer.add([numSamples.toInt() & 0xFF, (numSamples.toInt() >> 8) & 0xFF, (numSamples.toInt() >> 16) & 0xFF, (numSamples.toInt() >> 24) & 0xFF]);

    // Generate alternating 800Hz / 1200Hz alarm beep wave
    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      final double freq = (t % 0.4 < 0.2) ? 900.0 : 1300.0;
      final int val = ((127 * (1.0 + (t % (1.0 / freq) * freq * 2.0 - 1.0))).clamp(0, 255)).toInt();
      buffer.addByte(val);
    }

    return buffer.toBytes();
  }
}

