import 'package:flutter/material.dart';

class AppColors {
  // Primary — Indigo (Design System)
  static const Color indigoDark = Color(0xFF5B4CDB);
  static const Color indigo = Color(0xFF6366F1);
  static const Color indigoLight = Color(0xFFF2F3FC);
  static const Color indigoBg = Color(0xFFF9F9FF);
  static const Color financeCardBg = Color(0xFFEBF0FF);

  // Legacy Primary aliases (kept for compatibility with other screens)
  static const Color primaryLight = indigo;
  static const Color primaryDark = indigoDark;

  // Secondary Colors
  static const Color secondaryLight = green500;
  static const Color secondaryDark = green700;

  // Neutrals (Design System)
  static const Color black = Color(0xFF000000);
  static const Color gray950 = Color(0xFF111827);
  static const Color gray900 = Color(0xFF191C21);
  static const Color gray875 = Color(0xFF1E1E1E);
  static const Color gray850 = Color(0xFF212121);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray650 = Color(0xFF424752);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray450 = Color(0xFF727784);
  static const Color gray400 = Color(0xFF8F95A3);
  static const Color gray350 = Color(0xFF9CA3AF);
  static const Color gray300 = Color(0xFFB3B5BA);
  static const Color gray250 = Color(0xFFC0C3CC);
  static const Color gray200 = Color(0xFFC2C6D4);
  static const Color gray175 = Color(0xFFD2D6E4);
  static const Color gray150 = Color(0xFFDADADA);
  static const Color gray125 = Color(0xFFE1E2EA);
  static const Color gray100 = Color(0xFFE5E7EB);
  static const Color gray75 = Color(0xFFE7E8F0);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color white = Color(0xFFFFFFFF);

  // Specific UI text neutrals from Figma
  static const Color greetingText = Color(0xFF4D4D4D);
  static const Color splashSubtitle = Color(0xFFA3ACAC);
  static const Color splashMuted = Color(0xFF5F6A6A);

  // Background Colors
  static const Color backgroundLight = gray50;
  static const Color backgroundDark = gray950;

  // Blue (Design System)
  static const Color blue900 = Color(0xFF004088);
  static const Color blue800 = Color(0xFF0057B4);
  static const Color blue700 = Color(0xFF0F5BB9);
  static const Color blue600 = Color(0xFF1D4ED8);
  static const Color blue500 = Color(0xFF3B5BDB);
  static const Color blue300 = Color(0xFFBBD7FC);
  static const Color blue200 = Color(0xFFBDD1FF);
  static const Color blue150 = Color(0xFFD7E2FF);
  static const Color blue100 = Color(0xFFE5EDFF);
  static const Color blue75 = Color(0xFFEDF2FF);
  static const Color blue50 = Color(0xFFF2F3FC);

  // Green — Success & Positive (Design System)
  static const Color green700 = Color(0xFF059669);
  static const Color green600 = Color(0xFF1E7E34);
  static const Color green500 = Color(0xFF10B981);
  static const Color green200 = Color(0xFFABFFD4);
  static const Color green150 = Color(0xFFCEEBD6);
  static const Color green100 = Color(0xFFD1FAE5);
  static const Color green75 = Color(0xFFE6F4EA);
  static const Color green50 = Color(0xFFE7FCF1);
  static const Color groceryCardBg = Color(0xFFE0FAED);

  // Pink — Accent (Design System)
  static const Color pink500 = Color(0xFFEC4899);
  static const Color pink400 = Color(0xFFED529E);
  static const Color pink100 = Color(0xFFFFC4E6);
  static const Color pink50 = Color(0xFFFFE8F2);

  // Red — Error & Danger (Design System)
  static const Color red900 = Color(0xFF93000A);
  static const Color red800 = Color(0xFFA72830);
  static const Color red700 = Color(0xFFBA1A1A);
  static const Color red500 = Color(0xFFEF4444);
  static const Color red400 = Color(0xFFFA5252);
  static const Color red100 = Color(0xFFFFDAD6);
  static const Color red50 = Color(0xFFFFF8F7);

  // Orange — Warning & Caution (Design System)
  static const Color orange700 = Color(0xFFB45309);
  static const Color orange600 = Color(0xFFD97706);
  static const Color orange100 = Color(0xFFFFECCE);
  static const Color orange75 = Color(0xFFFEF3C7);
  static const Color orange50 = Color(0xFFFFFBEB);

  // Status Colors
  static const Color success = green500;
  static const Color warning = orange600;
  static const Color error = red500;
  static const Color info = indigo;

  // Priority Colors
  static const Color highPriority = red500;
  static const Color mediumPriority = orange600;
  static const Color lowPriority = green500;

  // Grocery Status Colors
  static const Color pending = gray500;
  static const Color inCart = indigo;
  static const Color purchased = green500;
}
