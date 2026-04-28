import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/audio_service.dart';
import '../widgets/welcome_screen.dart';
import '../widgets/message_bubble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showWelcome = true;
  bool _isLoading = false;
  final List<Message> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int? _playingIndex;

  // Suggested questions
  final List<String> _suggestions = [
    '🌸 जीवन का उद्देश्य क्या है?',
    '💛 मन को शांत कैसे करें?',
    '🔱 कर्म और भाग्य में क्या अंतर है?',
    '✨ डर और चिंता से कैसे मुक्ति पाएं?',
    '🙏 सच्चा धर्म क्या है?',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    AudioService.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = Message(text: text.trim(), type: MessageType.user);
    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
    });
    _textController.clear();
    _scrollToBottom();

    // API call
    final response = await ApiService.getKrishnaResponse(
      _messages.sublist(0, _messages.length - 1),
      text.trim(),
    );

    final krishnaMsg = Message(text: response, type: MessageType.krishna);
    setState(() {
      _messages.add(krishnaMsg);
      _isLoading = false;
    });
    _scrollToBottom();
  }

  Future<void> _playAudio(int index) async {
    final msg = _messages[index];
    if (_playingIndex == index && msg.isPlaying) {
      await AudioService.stop();
      setState(() {
        _messages[index].isPlaying = false;
        _playingIndex = null;
      });
      return;
    }

    // Stop previous
    if (_playingIndex != null) {
      await AudioService.stop();
      setState(() {
        _messages[_playingIndex!].isPlaying = false;
      });
    }

    setState(() {
      _messages[index].isPlaying = true;
      _playingIndex = index;
    });

    // Try ElevenLabs first
    final audioBytes = await ApiService.getKrishnaVoice(msg.text);
    if (audioBytes != null) {
      await AudioService.playElevenLabsAudio(audioBytes);
    } else {
      await AudioService.speakWithTts(msg.text);
    }

    setState(() {
      if (_playingIndex == index) {
        _messages[index].isPlaying = false;
        _playingIndex = null;
      }
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A0A00),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: const Color(0xFFFFD700).withOpacity(0.3)),
        ),
        title: Text(
          'संवाद मिटाएं?',
          style: GoogleFonts.tiro(color: const Color(0xFFFFD700)),
        ),
        content: Text(
          'सभी संदेश हट जाएंगे।',
          style: GoogleFonts.hind(color: const Color(0xFFFFE4B5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('नहीं', style: GoogleFonts.hind(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _messages.clear());
              Navigator.pop(ctx);
            },
            child: Text(
              'हाँ',
              style: GoogleFonts.hind(color: const Color(0xFFFFD700)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      return WelcomeScreen(
        onStart: () => setState(() => _showWelcome = false),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0D0802),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A0A00), Color(0xFF0D0802), Color(0xFF0A1020)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(child: _buildMessageList()),
              if (_messages.isEmpty) _buildSuggestions(),
              _buildInputBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFFFFD700).withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          // Om Logo
          GestureDetector(
            onTap: () => setState(() => _showWelcome = true),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'ॐ',
                  style: GoogleFonts.tiro(
                    fontSize: 22,
                    color: const Color(0xFF1A0A00),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: GoogleFonts.tiro(
                    fontSize: 17,
                    color: const Color(0xFFFFD700),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'कृष्ण जी उपस्थित हैं',
                      style: GoogleFonts.hind(
                        fontSize: 12,
                        color: const Color(0xFFFFE4B5).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Clear button
          if (_messages.isNotEmpty)
            IconButton(
              onPressed: _clearChat,
              icon: Icon(
                Icons.refresh_rounded,
                color: const Color(0xFFFFD700).withOpacity(0.6),
                size: 22,
              ),
              tooltip: 'नया संवाद',
            ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
    if (_messages.isEmpty) return const SizedBox.expand();
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (i == _messages.length && _isLoading) {
          return _buildTypingIndicator();
        }
        final msg = _messages[i];
        return MessageBubble(
          message: msg,
          onPlayAudio: msg.isKrishna ? () => _playAudio(i) : null,
        );
      },
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
              ),
            ),
            child: Center(
              child: Text(
                'ॐ',
                style: GoogleFonts.tiro(
                  fontSize: 18,
                  color: const Color(0xFF1A0A00),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2B3C),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFFFD700).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: List.generate(3, (i) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.3, end: 1.0),
                  duration: Duration(milliseconds: 500 + i * 200),
                  builder: (_, val, __) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Opacity(
                      opacity: val,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFD700),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Container(
      height: 200,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            'आज क्या पूछना चाहते हैं?',
            style: GoogleFonts.hind(
              fontSize: 14,
              color: const Color(0xFFFFD700).withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _suggestions.length,
              itemBuilder: (ctx, i) => GestureDetector(
                onTap: () => _sendMessage(_suggestions[i]),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.35),
                    ),
                    borderRadius: BorderRadius.circular(24),
                    color: const Color(0xFF1A0A00).withOpacity(0.6),
                  ),
                  child: Text(
                    _suggestions[i],
                    style: GoogleFonts.hind(
                      fontSize: 14,
                      color: const Color(0xFFFFE4B5),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: const Color(0xFFFFD700).withOpacity(0.15),
          ),
        ),
        color: const Color(0xFF0D0802),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A0A00),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFFFFD700).withOpacity(0.3),
                ),
              ),
              child: TextField(
                controller: _textController,
                style: GoogleFonts.hind(
                  fontSize: 15,
                  color: const Color(0xFFFFE4B5),
                ),
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: 'अपना प्रश्न पूछें... 🙏',
                  hintStyle: GoogleFonts.hind(
                    fontSize: 15,
                    color: const Color(0xFFFFE4B5).withOpacity(0.35),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _sendMessage(_textController.text),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.35),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Color(0xFF1A0A00),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
