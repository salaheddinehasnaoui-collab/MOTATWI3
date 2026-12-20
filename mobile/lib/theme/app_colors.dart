
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFF1B7F4D);
  static const Color primaryLight = Color(0xFFE4F3EA);
  static const Color primaryDark = Color(0xFF0F5C37);

  static const Color accent = Color(0xFFF28C28);
  static const Color accentLight = Color(0xFFFFEFDB);

  // Backgrounds
  static const Color background = Color(0xFFF4F9F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFF0F6F2);

  // Text Colors
  static const Color textPrimary = Color(0xFF16261D);
  static const Color darkGreen = Color(0xFF0F5C37);
  static const Color secondaryText = Color(0xFF6B7280);
  static const Color hint = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF269B67);
  static const Color successLight = Color(0xFFE7F5ED);

  static const Color warning = Color(0xFFE5A13A);
  static const Color warningLight = Color(0xFFFFF5E5);

  static const Color error = Color(0xFFDC5252);
  static const Color errorLight = Color(0xFFFDECEC);

  static const Color info = Color(0xFF3985C8);
  static const Color infoLight = Color(0xFFEAF3FC);

  // UI Elements
  static const Color border = Color(0xFFE0ECE4);
  static const Color divider = Color(0xFFE8F0EA);
  static const Color disabled = Color(0xFFBFC7C0);
  static const Color icon = Color(0xFF64746A);

  // Pastel tiles (stat cards)
  static const Color tileGreen = Color(0xFFD9EFE1);
  static const Color tileOrange = Color(0xFFFDE4C6);

  // Soft card shadow
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x140F5C37), blurRadius: 18, offset: Offset(0, 6)),
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      Color(0xFF1B7F4D),
      Color(0xFF0F5C37),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [
      Color(0xFFF7A44A),
      Color(0xFFF28C28),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
