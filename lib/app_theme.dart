import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const hotPink = Color(0xFFFF2D78);
  static const electricBlue = Color(0xFF2979FF);
  static const sunnyYellow = Color(0xFFFFD600);
  static const limeGreen = Color(0xFF76FF03);
  static const orange = Color(0xFFFF6D00);
  static const purple = Color(0xFFD500F9);

  // Rainbow tile gradients — one per tile index (cycles)
  static const List<List<Color>> tileGradients = [
    [Color(0xFFFF2D78), Color(0xFFFF6D00)], // pink→orange
    [Color(0xFFFF6D00), Color(0xFFFFD600)], // orange→yellow
    [Color(0xFFFFD600), Color(0xFF76FF03)], // yellow→lime
    [Color(0xFF76FF03), Color(0xFF00E5FF)], // lime→cyan
    [Color(0xFF00E5FF), Color(0xFF2979FF)], // cyan→blue
    [Color(0xFF2979FF), Color(0xFFD500F9)], // blue→purple
    [Color(0xFFD500F9), Color(0xFFFF2D78)], // purple→pink
  ];
}

class AppTextStyles {
  static TextStyle headline(double size) => GoogleFonts.fredoka(
    fontSize: size < 28 ? 28 : size,
    color: Colors.white,
    shadows: const [Shadow(blurRadius: 4, color: Colors.black38)],
  );

  static TextStyle tile(double size) => GoogleFonts.fredoka(
    fontSize: size < 28 ? 28 : size,
    color: Colors.white,
    fontWeight: FontWeight.bold,
  );

  static TextStyle body(double size) => GoogleFonts.nunito(
    fontSize: size < 28 ? 28 : size,
    color: Colors.white,
    fontWeight: FontWeight.w700,
  );
}
