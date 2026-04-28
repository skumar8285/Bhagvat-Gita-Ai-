import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/message.dart';

class ApiService {
  static const String _claudeUrl = 'https://api.anthropic.com/v1/messages';
  static const String _elevenLabsUrl = 'https://api.elevenlabs.io/v1/text-to-speech';

  // Claude se response lena
  static Future<String> getKrishnaResponse(List<Message> history, String userMessage) async {
    try {
      List<Map<String, dynamic>> messages = [];

      // Conversation history add karo (last 10)
      final recentHistory = history.length > 10 ? history.sublist(history.length - 10) : history;
      for (var msg in recentHistory) {
        messages.add({
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.text,
        });
      }
      messages.add({'role': 'user', 'content': userMessage});

      final response = await http.post(
        Uri.parse(_claudeUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': AppConstants.anthropicKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': AppConstants.claudeModel,
          'max_tokens': 500,
          'system': AppConstants.krishnaSystemPrompt,
          'messages': messages,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['content'][0]['text'] as String;
      } else {
        throw Exception('Claude API Error: ${response.statusCode}');
      }
    } catch (e) {
      return 'हे पार्थ, इस समय संवाद संभव नहीं। कृपया पुनः प्रयास करो। 🙏\n\n(Error: $e)';
    }
  }

  // ElevenLabs TTS — audio bytes return karo
  static Future<List<int>?> getKrishnaVoice(String text) async {
    try {
      // Clean text for TTS
      final cleanText = text
          .replaceAll(RegExp(r'[🙏🌸✨💛🎵🔱]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      final response = await http.post(
        Uri.parse('$_elevenLabsUrl/${AppConstants.elevenLabsVoiceId}'),
        headers: {
          'Content-Type': 'application/json',
          'xi-api-key': AppConstants.elevenLabsKey,
        },
        body: jsonEncode({
          'text': cleanText,
          'model_id': 'eleven_multilingual_v2',
          'voice_settings': {
            'stability': 0.75,
            'similarity_boost': 0.85,
            'style': 0.3,
            'use_speaker_boost': true,
          },
        }),
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
