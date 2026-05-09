import 'package:flutter/material.dart';
import 'app_colors.dart';

/// PettyCash Design System — Spacing, Radius & Elevation

// ─────────────────────────────────────────────────────────
// SPACING
// Based on 4pt grid. Use multiples for consistency.
// ─────────────────────────────────────────────────────────
abstract class AppSpacing {
  static const double x1  = 4.0;
  static const double x2  = 8.0;
  static const double x3  = 12.0;
  static const double x4  = 16.0;
  static const double x5  = 20.0;
  static const double x6  = 24.0;
  static const double x7  = 28.0;
  static const double x8  = 32.0;
  static const double x10 = 40.0;
  static const double x12 = 48.0;
  static const double x16 = 64.0;

  // Semantic aliases
  static const double pagePadding       = x4;   // 16 — main page horizontal padding
  static const double pageTop           = x6;   // 24 — top padding inside body
  static const double sectionGap        = x6;   // 24 — between sections
  static const double cardPadding       = x4;   // 16 — inside cards
  static const double cardPaddingLarge  = x5;   // 20 — larger cards
  static const double itemGap           = x3;   // 12 — between list items
  static const double tightGap          = x2;   //  8 — between label + value
  static const double inlineGap         = x2;   //  8 — icon + text inline
  static const double formFieldGap      = x4;   // 16 — between form fields
  static const double buttonHeight      = 52.0; // primary button height
  static const double inputHeight       = 52.0; // text field height
  static const double appBarHeight      = 56.0;
  static const double bottomNavHeight   = 64.0;
  static const double chipHeight        = 28.0;
}

// ─────────────────────────────────────────────────────────
// RADIUS
// ─────────────────────────────────────────────────────────
abstract class AppRadius {
  static const double none   = 0;
  static const double xs     = 4.0;
  static const double sm     = 8.0;
  static const double md     = 12.0;
  static const double lg     = 16.0;
  static const double xl     = 20.0;
  static const double xxl    = 28.0;
  static const double full   = 999.0;

  // Semantic aliases
  static const double card    = md;   // 12 — standard card
  static const double input   = sm;   //  8 — text fields
  static const double button  = sm;   //  8 — buttons
  static const double badge   = full; // pill badges
  static const double chip    = full;
  static const double modal   = lg;   // 16 — bottom sheets

  static BorderRadius cardBorderRadius  = BorderRadius.circular(card);
  static BorderRadius inputBorderRadius = BorderRadius.circular(input);
  static BorderRadius buttonBorderRadius = BorderRadius.circular(button);
  static BorderRadius badgeBorderRadius = BorderRadius.circular(badge);
  static BorderRadius modalBorderRadius = const BorderRadius.vertical(
    top: Radius.circular(modal),
  );
}

// ─────────────────────────────────────────────────────────
// ELEVATION / SHADOWS
// ─────────────────────────────────────────────────────────
abstract class AppShadows {
  // Subtle, warm-tinted shadows — not harsh greys
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0A1E1C16),
      blurRadius: 8,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x0A1E1C16),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> cardHover = [
    BoxShadow(
      color: Color(0x141E1C16),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A1E1C16),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> elevated = [
    BoxShadow(
      color: Color(0x1A1E1C16),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0A1E1C16),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> none = [];

  // Input focus ring (subtle glow)
  static List<BoxShadow> inputFocus = [
    BoxShadow(
      color: AppColors.brand500.withOpacity(0.20),
      blurRadius: 0,
      spreadRadius: 3,
      offset: Offset.zero,
    ),
  ];
}