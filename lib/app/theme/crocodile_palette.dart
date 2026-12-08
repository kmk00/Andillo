import 'package:material_ui/material_ui.dart';

/// Crocodile / mint-forest palette used by the placeholder visual identity.
///
/// The whole visual layer is token-based so the final design can replace these
/// values without touching feature widgets.
abstract final class CrocodilePalette {
  static const bgDeep = Color(0xFF07110B);
  static const bg = Color(0xFF0B1A12);
  static const surface = Color(0xFF10251A);
  static const surfaceAlt = Color(0xFF163322);
  static const surfaceHi = Color(0xFF1D422C);
  static const border = Color(0xFF2C5A3E);

  static const text = Color(0xFFF3FFF4);
  static const textMuted = Color(0xFFB9D9C2);
  static const textFaint = Color(0xFF7FA58D);

  static const primary = Color(0xFFA8F0B8);
  static const primaryStrong = Color(0xFF5FD37F);
  static const primarySoft = Color(0xFFD8FFE0);
  static const secondary = Color(0xFF7ED9C0);
  static const cream = Color(0xFFF5F0D8);

  static const amber = Color(0xFFF5C06B);
  static const coral = Color(0xFFF07A8A);
  static const sky = Color(0xFF8EC9FF);
}
