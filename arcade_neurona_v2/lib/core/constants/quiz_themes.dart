import 'package:flutter/material.dart';

enum QuizTheme { steampunk, cyberpunk, royal }

class ThemeConfig {
  final RadialGradient bgGradient;
  final Color accentColor;
  final Color cardColor;
  final Color selectedColor;
  final Color timerBg;
  final Color bonusBg;
  final Color roundBadgeColor;
  final String lottiePath;

  const ThemeConfig({
    required this.bgGradient,
    required this.accentColor,
    required this.cardColor,
    required this.selectedColor,
    required this.timerBg,
    required this.bonusBg,
    required this.roundBadgeColor,
    required this.lottiePath,
  });

  factory ThemeConfig.forTheme(QuizTheme theme) {
    switch (theme) {
      case QuizTheme.cyberpunk:
        return const ThemeConfig(
          bgGradient: RadialGradient(colors: [Color(0xFF001242), Color(0xFF000000)], radius: 1.2),
          accentColor: Color(0xFF00F5FF),
          cardColor: Color(0xB01A1A2E),
          selectedColor: Color(0xFFBD00FF),
          timerBg: Color(0xFF16213E),
          bonusBg: Color(0xFF533483),
          roundBadgeColor: Color(0xFF00F5FF),
          lottiePath: 'assets/lottie/grid00.json',
        );
      case QuizTheme.royal:
        return const ThemeConfig(
          bgGradient: RadialGradient(colors: [Color(0xFF1A472A), Color(0xFF0A2310)], radius: 1.2),
          accentColor: Color(0xFF4FD22B),
          cardColor: Color(0xB01A1A2E),
          selectedColor: Color(0xFF02948D),
          timerBg: Color(0xB01A1A2E),
          bonusBg: Color(0xFF2E4144),
          roundBadgeColor: Color(0xFFED7F3A),
          lottiePath: 'assets/lottie/pulse00.json',
        );
      default: // steampunk
        return const ThemeConfig(
          bgGradient: RadialGradient(colors: [Color(0xFF4E342E), Color(0xFF21100D)], radius: 1.2),
          accentColor: Color(0xFFC5A059),
          cardColor: Color(0x8C3E2723),
          selectedColor: Color(0xFF1A237E),
          timerBg: Color(0xFF424242),
          bonusBg: Color(0xFFBF360C),
          roundBadgeColor: Colors.red,
          lottiePath: 'assets/lottie/gears00.json',
        );
    }
  }
}