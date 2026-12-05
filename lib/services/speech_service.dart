import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import 'system_service.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isSpeechInitialized = false;
  bool _isAkshuSpeaking = false;
  bool _isActiveListening = false;
  bool _isSwitching = false;

  bool get isListening => _speech.isListening;
  bool get isSpeaking => _isAkshuSpeaking;
  bool get isActiveListening => _isActiveListening;
  bool get isInitialized => _isSpeechInitialized;

  // Sound level broadcast stream for real-time live voice visualization
  final StreamController<double> _soundLevelController = StreamController<double>.broadcast();
  Stream<double> get soundLevelStream => _soundLevelController.stream;

  // Available locales cache
  List<stt.LocaleName> _availableLocales = [];
  List<stt.LocaleName> get availableLocales => _availableLocales;

  String? _preferredLocale;
  String? get preferredLocale => _preferredLocale;
  set preferredLocale(String? loc) => _preferredLocale = loc;

  // Wake keywords list strictly for AKSHU (Telugu, English, and phonetic variations)
  static const List<String> wakeKeywords = [
    'hey akshu',
    'ok akshu',
    'hello akshu',
    'akshu',
    'హే అక్షు',
    'అక్షు',
    'ఓయ్ అక్షు',
    'చెప్పు అక్షు',
    'చెప్పండి అక్షు',
    'cheppu akshu',
    'chepandi akshu',
    // Common phonetic variations from Google Speech-to-Text on Indian accents
    'hey axu',
    'hey aksu',
    'hey actual',
    'hey axo',
    'hey action',
    'hey akshay',
    'hey akshya',
    'hey akshat',
    'hey archu',
    'hey acchu',
    'hey askhu',
    'hey ashu',
    'hey anshu',
  ];

  Timer? _silenceTimer;

  Future<bool> initSpeech() async {
    // 1. Explicitly check & request microphone permission natively
    final hasPerm = await SystemService.hasRecordAudioPermission();
    if (!hasPerm) {
      await SystemService.requestRecordAudioPermission();
    }

    if (_isSpeechInitialized) return true;

    try {
      _isSpeechInitialized = await _speech.initialize(
        debugLogging: kDebugMode,
        onError: (val) {
          debugPrint("SpeechService onError: ${val.errorMsg} (permanent: ${val.permanent})");
          _soundLevelController.add(0.0);
          _isActiveListening = false;
        },
        onStatus: (val) {
          debugPrint("SpeechService onStatus: $val");
          if (val == 'done' || val == 'notListening') {
            _soundLevelController.add(0.0);
            _isActiveListening = false;
          }
        },
      );

      if (_isSpeechInitialized) {
        _availableLocales = await _speech.locales();
        debugPrint("SpeechService: Available locales count = ${_availableLocales.length}");
      }
    } catch (e) {
      debugPrint("SpeechService initialize exception: $e");
      _isSpeechInitialized = false;
    }

    await _initTts();
    return _isSpeechInitialized;
  }

  Future<void> _initTts() async {
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(0.48);
    await _flutterTts.setPitch(0.92);
    await _flutterTts.awaitSpeakCompletion(true);
  }

  /// Start active voice listening with automatic silence detection & sound level feedback
  /// Listens once without looping or repeated beep sounds!
  Future<bool> startListening({
    required Function(String recognizedWords) onResult,
    Function(String finalWords)? onDone,
    Function(String errorMsg)? onError,
    String? localeId,
  }) async {
    if (_isSwitching) return false;
    _isSwitching = true;

    _isActiveListening = true;
    _silenceTimer?.cancel();

    // Ensure any ongoing speech recognition is stopped
    if (_speech.isListening) {
      await _speech.stop();
      await Future.delayed(const Duration(milliseconds: 150));
    }

    final available = await initSpeech();
    if (!available) {
      _isSwitching = false;
      _isActiveListening = false;
      onError?.call("Microphone permission required to talk to AKSHU.");
      return false;
    }

    String currentWords = "";

    // Normalize target locale format (e.g. te_IN -> te-IN)
    String? targetLocale = localeId ?? _preferredLocale;
    if (targetLocale != null) {
      targetLocale = targetLocale.replaceAll('_', '-');
    }

    try {
      await _speech.listen(
        onResult: (result) {
          currentWords = result.recognizedWords;
          debugPrint("Live Speech Result: $currentWords (final: ${result.finalResult})");
          onResult(currentWords);

          // Reset silence timer on every new word recognized: wait 2 seconds of silence
          _silenceTimer?.cancel();
          _silenceTimer = Timer(const Duration(milliseconds: 2000), () async {
            if (_isActiveListening && currentWords.trim().isNotEmpty) {
              _isActiveListening = false;
              await stopListening();
              onDone?.call(currentWords.trim());
            }
          });

          if (result.finalResult && currentWords.trim().isNotEmpty) {
            _silenceTimer?.cancel();
            _isActiveListening = false;
            onDone?.call(currentWords.trim());
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 4),
        listenOptions: stt.SpeechListenOptions(
          listenMode: stt.ListenMode.dictation, // Dictation mode captures full sentences accurately
          cancelOnError: false,
          partialResults: true,
        ),
        onSoundLevelChange: (level) {
          final norm = ((level + 2.0) / 10.0).clamp(0.0, 1.0);
          _soundLevelController.add(norm);
        },
        localeId: targetLocale,
      );
      return true;
    } catch (e) {
      debugPrint("Error in startListening: $e");
      onError?.call("Microphone error: $e");
      return false;
    } finally {
      _isSwitching = false;
    }
  }

  Future<void> stopListening() async {
    _silenceTimer?.cancel();
    _isActiveListening = false;
    _soundLevelController.add(0.0);
    if (_speech.isListening) {
      await _speech.stop();
    }
  }

  /// Speak in exact matched language (Telugu, English, Hindi, Tamil)
  Future<void> speak(String text, {String? forcedLanguage}) async {
    if (text.isEmpty) return;

    _isAkshuSpeaking = true;
    _silenceTimer?.cancel();

    if (_speech.isListening) {
      await _speech.stop();
      await Future.delayed(const Duration(milliseconds: 150));
    }

    String lang = forcedLanguage ?? _detectLanguage(text);

    // Use ElevenLabs Jarvis HD Voice for English output!
    if (lang == 'en-IN' || lang == 'en-US') {
      try {
        final played = await _speakElevenLabs(text);
        if (played) {
          _isAkshuSpeaking = false;
          return;
        }
      } catch (e) {
        debugPrint("ElevenLabs fallback to device TTS: $e");
      }
    }

    try {
      await _flutterTts.setLanguage(lang);
    } catch (_) {
      await _flutterTts.setLanguage('te-IN');
    }

    // Set voice acoustics
    if (lang == 'te-IN' || lang == 'te_IN') {
      await _flutterTts.setPitch(0.92);
      await _flutterTts.setSpeechRate(0.48);
    } else {
      await _flutterTts.setPitch(0.95);
      await _flutterTts.setSpeechRate(0.50);
    }

    await _flutterTts.speak(text);

    // Allow hardware audio focus and speaker buffer to cleanly settle
    await Future.delayed(const Duration(milliseconds: 350));
    _isAkshuSpeaking = false;
  }

  Future<bool> _speakElevenLabs(String text) async {
    if (AppConstants.elevenLabsApiKey.isEmpty) return false;
    final url = Uri.parse(
      'https://api.elevenlabs.io/v1/text-to-speech/${AppConstants.elevenLabsVoiceId}',
    );

    final response = await http.post(
      url,
      headers: {
        'xi-api-key': AppConstants.elevenLabsApiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': text,
        'model_id': AppConstants.elevenLabsModelId,
        'voice_settings': {
          'stability': 0.5,
          'similarity_boost': 0.8,
        },
      }),
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
      await _audioPlayer.stop();
      final completer = Completer<void>();
      late StreamSubscription sub;
      sub = _audioPlayer.onPlayerComplete.listen((_) {
        sub.cancel();
        if (!completer.isCompleted) completer.complete();
      });

      await _audioPlayer.play(BytesSource(response.bodyBytes));
      await completer.future.timeout(
        const Duration(seconds: 45),
        onTimeout: () => sub.cancel(),
      );
      return true;
    }
    return false;
  }

  Future<void> speakAkshu(String text, {String? forcedLanguage}) async {
    await speak(text, forcedLanguage: forcedLanguage);
  }

  Future<void> stopSpeaking() async {
    _isAkshuSpeaking = false;
    await _flutterTts.stop();
    await _audioPlayer.stop();
  }

  String _detectLanguage(String text) {
    final teluguRegex = RegExp(r'[\u0C00-\u0C7F]');
    if (teluguRegex.hasMatch(text)) return 'te-IN';

    final hindiRegex = RegExp(r'[\u0900-\u097F]');
    if (hindiRegex.hasMatch(text)) return 'hi-IN';

    final tamilRegex = RegExp(r'[\u0B80-\u0BFF]');
    if (tamilRegex.hasMatch(text)) return 'ta-IN';

    return 'en-IN';
  }
}
