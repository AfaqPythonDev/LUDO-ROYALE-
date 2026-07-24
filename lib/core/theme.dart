import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/enums.dart';

class AppTheme {
  // Midnight Royale Color Palette
  static const Color background = Color(0xFF12142B);
  static const Color surface = Color(0xFF1C1F3A);
  static const Color surfaceLight = Color(0xFF272B4D);

  static const Color accent = Color(0xFFF5B301); // Royal Gold
  static const Color accentDark = Color(0xFFC98F00);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9BA0C5);

  static const Color playerRed = Color(0xFFE94560);
  static const Color playerGreen = Color(0xFF2ECC71);
  static const Color playerYellow = Color(0xFFF1C40F);
  static const Color playerBlue = Color(0xFF3498DB);

  static const Color boardCell = Color(0xFFF4F1E8);
  static const Color safeCell = Color(0xFFE8E2D0);
  static const Color success = Color(0xFF2ECC71);

  static LinearGradient getPlayerGradient(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return const LinearGradient(
          colors: [Color(0xFFFF5252), Color(0xFFE94560), Color(0xFF9E1B32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PlayerColor.green:
        return const LinearGradient(
          colors: [Color(0xFF2ECC71), Color(0xFF27AE60), Color(0xFF145A32)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PlayerColor.yellow:
        return const LinearGradient(
          colors: [Color(0xFFFFD54F), Color(0xFFF1C40F), Color(0xFFB7950B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PlayerColor.blue:
        return const LinearGradient(
          colors: [Color(0xFF4FC3F7), Color(0xFF3498DB), Color(0xFF1B4F72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  // Gradients
  static const LinearGradient goldGradient = LinearGradient(
    colors: [
      Color(0xFFFFD34E),
      Color(0xFFF5B301),
      Color(0xFFC98F00),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const RadialGradient backgroundGradient = RadialGradient(
    center: Alignment(0.0, -0.2),
    radius: 1.2,
    colors: [
      Color(0xFF1F2347),
      Color(0xFF12142B),
    ],
  );

  // Helper to map PlayerColor enum to Color
  static Color getPlayerColor(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return playerRed;
      case PlayerColor.green:
        return playerGreen;
      case PlayerColor.yellow:
        return playerYellow;
      case PlayerColor.blue:
        return playerBlue;
    }
  }

  static String getPlayerNameDefault(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return "Red Player";
      case PlayerColor.green:
        return "Green Player";
      case PlayerColor.yellow:
        return "Yellow Player";
      case PlayerColor.blue:
        return "Blue Player";
    }
  }

  // Box Shadows & Glows
  static List<BoxShadow> goldGlow = [
    const BoxShadow(
      color: Color(0x59F5B301),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> playerGlow(PlayerColor color) {
    final c = getPlayerColor(color);
    return [
      BoxShadow(
        color: c.withOpacity(0.4),
        blurRadius: 16,
        spreadRadius: 2,
      ),
    ];
  }

  // ThemeData
  static ThemeData get themeData {
    final baseText = GoogleFonts.poppinsTextTheme();
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      primaryColor: accent,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentDark,
        surface: surface,
        background: background,
      ),
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.poppins(
          fontSize: 38,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textSecondary,
        ),
      ),
    );
  }
}
