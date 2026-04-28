import 'package:flutter_tts/flutter_tts.dart';

class OmBellService {
  static final FlutterTts _tts = FlutterTts();

  // Om sound simulate karo TTS se
  static Future<void> playOm() async {
    await _tts.setLanguage('hi-IN');
    await _tts.setPitch(0.5);
    await _tts.setSpeechRate(0.3);
    await _tts.speak('ॐ');
    await Future.delayed(const Duration(seconds: 2));
  }
}
