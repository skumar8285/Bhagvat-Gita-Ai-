import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onStart;
  const WelcomeScreen({super.key, required this.onStart});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1A0A00),
            Color(0xFF3D1C02),
            Color(0xFF6B3A0A),
            Color(0xFF1A0A00),
          ],
        ),
      ),
      child: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Om Symbol
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'ॐ',
                      style: GoogleFonts.tiro(
                        fontSize: 72,
                        color: const Color(0xFF1A0A00),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // App Title
              Text(
                'श्री कृष्ण',
                style: GoogleFonts.tiro(
                  fontSize: 42,
                  color: const Color(0xFFFFD700),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'गीता संवाद',
                style: GoogleFonts.tiro(
                  fontSize: 28,
                  color: const Color(0xFFFFA500),
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 16),

              // Subtitle
              Text(
                'भगवद् गीता का दिव्य ज्ञान',
                style: GoogleFonts.hind(
                  fontSize: 16,
                  color: const Color(0xFFFFE4B5),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI-Powered Spiritual Guidance',
                style: GoogleFonts.lato(
                  fontSize: 13,
                  color: const Color(0xFFFFD700).withOpacity(0.7),
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 60),

              // Shloka
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '"यदा यदा हि धर्मस्य\nग्लानिर्भवति भारत"',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.tiro(
                          fontSize: 16,
                          color: const Color(0xFFFFD700),
                          fontStyle: FontStyle.italic,
                          height: 1.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '— भगवद् गीता 4.7',
                        style: GoogleFonts.hind(
                          fontSize: 13,
                          color: const Color(0xFFFFE4B5).withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 48),

              // Start Button
              GestureDetector(
                onTap: widget.onStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
                    ),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.spa,
                        color: Color(0xFF1A0A00),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'संवाद प्रारंभ करें',
                        style: GoogleFonts.hind(
                          fontSize: 18,
                          color: const Color(0xFF1A0A00),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
