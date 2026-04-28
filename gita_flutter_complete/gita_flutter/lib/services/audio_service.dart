import 'dart:io';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  static final AudioPlayer _player = AudioPlayer();
  static final FlutterTts _tts = FlutterTts();
  static bool _ttsInitialized = false;

  static Future<void> _initTts() async {
    if (_ttsInitialized) return;
    await _tts.setLanguage('hi-IN');
    await _tts.setPitch(0.8);
    await _tts.setSpeechRate(0.85);
    await _tts.setVolume(1.0);
    _ttsInitialized = true;
  }

  // ElevenLabs audio play karo
  static Future<void> playElevenLabsAudio(List<int> audioBytes) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/krishna_voice.mp3');
      await file.writeAsBytes(Uint8List.fromList(audioBytes));
      await _player.setFilePath(file.path);
      await _player.play();
    } catch (e) {
      // ignore
    }
  }

  // Flutter TTS fallback
  static Future<void> speakWithTts(String text) async {
    await _initTts();
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _player.stop();
    await _tts.stop();
  }

  static bool get isPlaying => _player.playing;

  static Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  static void dispose() {
    _player.dispose();
  }
}
