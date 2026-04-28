import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  factory VoiceService() => _instance;
  VoiceService._internal();
  static final VoiceService _instance = VoiceService._internal();

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isSttInitialized = false;

  /// Initialize Speech-to-Text
  Future<bool> initSpeech() async {
    if (_isSttInitialized) return true;
    _isSttInitialized = await _speechToText.initialize(
      onError: (error) => print('STT Error: $error'),
      onStatus: (status) => print('STT Status: $status'),
    );
    return _isSttInitialized;
  }

  /// Start listening and returning text.
  Future<bool> startListening({
    required Function(String) onResult,
    required String localeId,
  }) async {
    if (!_isSttInitialized) {
      final bool initialized = await initSpeech();
      if (!initialized) return false;
    }

    if (_speechToText.isListening) {
      await stopListening();
    }

    // Attempt to start listening
    await _speechToText.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords);
      },
      localeId: localeId,
      cancelOnError: true,
      partialResults: true,
      listenMode: ListenMode.dictation,
    );
    return true;
  }

  /// Stop listening
  Future<void> stopListening() async {
    await _speechToText.stop();
  }

  /// Check if actively listening
  bool get isListening => _speechToText.isListening;

  /// Initialize and speak text via TTS
  Future<void> speak(String text, String languageCode) async {
    await _flutterTts.setLanguage(languageCode);
    
    // We can also configure pitch and speech rate based on preference
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    // Some engines like iOS require specific voice IDs, but language code works as a generic fallback.
    await _flutterTts.speak(text);
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }
}
