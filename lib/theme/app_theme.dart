import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Eagle Motors brand palette (from the Brand Identity Guidelines).
abstract final class EagleColors {
  static const maroon = Color(0xFF5D0F1D); // Eagle Maroon
  static const maroonLight = Color(0xFF7A1B2E);
  static const maroonGlow = Color(0xFF8A2236);
  static const maroonDeep = Color(0xFF3A0812);
  static const coral = Color(0xFFF55B59); // Coral Signal
  static const coralDark = Color(0xFFC8403F);
  static const white = Color(0xFFFFFFFF); // Pure White
  static const slate = Color(0xFF32353A); // Carbon Slate
  static const cream = Color(0xFFF2F1EC);
  static const surface = Color(0xFFFCFAF9);
  static const muted = Color(0xFF6B6E73);
  static const blush = Color(0xFFFBF3F1);
}

/// Brand typography: Montserrat 800 (display), Inter 400 (body), Lora 500 (accent).
abstract final class EagleText {
  static TextStyle display(double size, {Color color = EagleColors.slate, bool italic = false}) =>
      GoogleFonts.montserrat(
        fontSize: size,
        fontWeight: FontWeight.w800,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: color,
        height: 1.12,
      );

  static TextStyle body(double size,
          {Color color = EagleColors.slate, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color, height: 1.4);

  static TextStyle accent(double size, {Color color = EagleColors.white}) => GoogleFonts.lora(
        fontSize: size,
        fontWeight: FontWeight.w500,
        fontStyle: FontStyle.italic,
        color: color,
      );
}

ThemeData buildEagleTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: EagleColors.maroon,
      primary: EagleColors.maroon,
      secondary: EagleColors.coral,
      surface: EagleColors.surface,
    ),
    scaffoldBackgroundColor: EagleColors.surface,
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

/// Asset paths.
abstract final class EagleAssets {
  static const emblem = 'assets/images/emblem.png';
  static const carFront = 'assets/images/car_front.png';
  static const carSide = 'assets/images/car_side.png';
  static const carRear = 'assets/images/car_rear.png';
  static const wedding = 'assets/images/wedding.jpg';
  static const graduation = 'assets/images/graduation.jpg';
  static const vipEvent = 'assets/images/vip_event.jpg';
}
