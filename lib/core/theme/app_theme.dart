import 'package:flutter/material.dart';

const emerald = Color(0xFF123B2D);
const gold = Color(0xFFD5B66D);
const cream = Color(0xFFF7F5EE);
const night = Color(0xFF202A25);

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: emerald, brightness: b)
      .copyWith(
    primary: dark ? gold : emerald,
    onPrimary: dark ? night : Colors.white,
    secondary: gold,
    surface: dark ? night : cream,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
  );
}
