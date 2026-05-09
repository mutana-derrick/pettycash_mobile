import 'package:flutter/material.dart';

/// PettyCash Design System — Color Palette
/// Primary: Amber/Gold (brand identity)
/// Neutral: Warm slate greys
/// Semantic: Green / Red / Amber / Blue for statuses

abstract class AppColors {
  // ─────────────────────────────────────────
  // BRAND — Yellow / Amber Gold
  // ─────────────────────────────────────────
  static const Color brand100 = Color(0xFFFFFDF8);
  static const Color brand200 = Color(0xFFFFF6E2);
  static const Color brand300 = Color(0xFFFFE8B5);
  static const Color brand400 = Color(0xFFFFD56D);
  static const Color brand500 = Color(0xFFFFC648); // Primary brand
  static const Color brand600 = Color(0xFFF5B128); // Darker accent
  static const Color brand700 = Color(0xFFD4911A);
  static const Color brand800 = Color(0xFFAA7010);
  static const Color brand900 = Color(0xFF7A4E08);

  // ─────────────────────────────────────────
  // NEUTRAL — Warm Slate (not cold grey)
  // ─────────────────────────────────────────
  static const Color neutral0   = Color(0xFFFFFFFF);
  static const Color neutral50  = Color(0xFFFAF9F7); // App background
  static const Color neutral100 = Color(0xFFF3F2EF);
  static const Color neutral150 = Color(0xFFEBE9E4);
  static const Color neutral200 = Color(0xFFDEDCD6);
  static const Color neutral300 = Color(0xFFC4C0B8);
  static const Color neutral400 = Color(0xFF9E9A91);
  static const Color neutral500 = Color(0xFF6E6A62);
  static const Color neutral600 = Color(0xFF4E4A43);
  static const Color neutral700 = Color(0xFF343129);
  static const Color neutral800 = Color(0xFF1E1C16);
  static const Color neutral900 = Color(0xFF100F0A);

  // ─────────────────────────────────────────
  // SEMANTIC — Status Colors
  // ─────────────────────────────────────────

  // Success / Approved
  static const Color successBg     = Color(0xFFF0FAF4);
  static const Color successBorder  = Color(0xFFBBE8CC);
  static const Color successText    = Color(0xFF1A7A40);
  static const Color successIcon    = Color(0xFF22A05A);

  // Warning / Pending / Returned
  static const Color warningBg     = Color(0xFFFFFBEB);
  static const Color warningBorder  = Color(0xFFFFE08A);
  static const Color warningText    = Color(0xFF925C0A);
  static const Color warningIcon    = Color(0xFFF5A623);

  // Danger / Rejected
  static const Color dangerBg      = Color(0xFFFFF5F5);
  static const Color dangerBorder   = Color(0xFFFFCDD2);
  static const Color dangerText     = Color(0xFFB71C1C);
  static const Color dangerIcon     = Color(0xFFE53935);

  // Info / Pending DAF
  static const Color infoBg        = Color(0xFFF0F6FF);
  static const Color infoBorder     = Color(0xFFBDD4FF);
  static const Color infoText       = Color(0xFF1A3F7A);
  static const Color infoIcon       = Color(0xFF2563EB);

  // Neutral / Draft
  static const Color mutedBg       = Color(0xFFF5F4F2);
  static const Color mutedBorder    = Color(0xFFD8D5CE);
  static const Color mutedText      = Color(0xFF6E6A62);

  // ─────────────────────────────────────────
  // SURFACES & BACKGROUNDS
  // ─────────────────────────────────────────
  static const Color pageBackground    = neutral50;
  static const Color surfaceCard       = neutral0;
  static const Color surfaceElevated   = neutral0;
  static const Color surfaceSubtle     = neutral100;
  static const Color divider           = neutral150;
  static const Color border            = neutral200;
  static const Color borderFocus       = brand500;

  // ─────────────────────────────────────────
  // TEXT
  // ─────────────────────────────────────────
  static const Color textPrimary   = neutral800;
  static const Color textSecondary = neutral500;
  static const Color textTertiary  = neutral400;
  static const Color textDisabled  = neutral300;
  static const Color textOnBrand   = neutral900; // text on yellow bg
  static const Color textLink      = brand700;

  // ─────────────────────────────────────────
  // INTERACTIVE
  // ─────────────────────────────────────────
  static const Color primaryButton        = brand500;
  static const Color primaryButtonHover   = brand600;
  static const Color primaryButtonText    = neutral900;
  static const Color secondaryButton      = neutral0;
  static const Color secondaryButtonBorder = neutral200;
  static const Color secondaryButtonText  = neutral700;
  static const Color destructiveButton    = dangerIcon;
  static const Color destructiveButtonText = neutral0;

  // ─────────────────────────────────────────
  // ICON DEFAULTS
  // ─────────────────────────────────────────
  static const Color iconPrimary   = neutral600;
  static const Color iconSecondary = neutral400;
  static const Color iconBrand     = brand600;
}