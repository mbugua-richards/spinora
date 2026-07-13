import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FortuneTrailTheme {
  static const Color sunsetEmber = Color(0xFFFF6B35);
  static const Color savannaGold = Color(0xFFFFC94D);
  static const Color deepCanopy = Color(0xFF1B4332);
  static const Color duskViolet = Color(0xFF6A4C93);
  static const Color warmIvory = Color(0xFFFFF6E9);
  static const Color emberRed = Color(0xFFE63946);

  static const Color nearBlack = Color(0xFF0A1A10);
  static const Color tealCompleted = Color(0xFF2A9D8F);
  static const Color grayLocked = Color(0xFF5A6A5A);

  static const Color reelBg = Color(0xFF120F1A);
  static const Color reelCellBg = Color(0xFFF5ECD7);

  static Gradient goldGradient = LinearGradient(
    colors: [savannaGold, const Color(0xFFD4962A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Gradient sunsetGradient = RadialGradient(
    colors: [const Color(0xFFFF8F65), sunsetEmber],
    center: Alignment.center,
    radius: 0.8,
  );

  static Gradient duskGradient = RadialGradient(
    colors: [duskViolet, deepCanopy, nearBlack],
    center: Alignment.topCenter,
    radius: 1.2,
  );

  static Gradient reelGoldGradient = LinearGradient(
    colors: [savannaGold, const Color(0xFFB8860B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Gradient progressGradient = LinearGradient(
    colors: [savannaGold, sunsetEmber],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static TextTheme get displayText {
    return GoogleFonts.baloo2TextTheme(
      const TextTheme(),
    ).apply(
      bodyColor: warmIvory,
      displayColor: warmIvory,
    );
  }

  static TextTheme get bodyText {
    return GoogleFonts.nunitoSansTextTheme(
      const TextTheme(),
    ).apply(
      bodyColor: warmIvory,
      displayColor: warmIvory,
    );
  }

  static ThemeData get theme {
    final base = ThemeData.dark();
    return base.copyWith(
      textTheme: displayText.merge(bodyText),
      primaryColor: sunsetEmber,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
    );
  }
}
