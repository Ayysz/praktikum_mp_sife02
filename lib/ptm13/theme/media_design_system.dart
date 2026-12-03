// File: lib/ptm13/theme/media_design_system.dart
// Clean Design System tokens untuk modul Pertemuan 13 (Media Audio & Video Player)

import 'package:flutter/material.dart';

class MediaDesignSystem {
  const MediaDesignSystem._();

  // ===========================================================================
  // 1. COLOR PALETTE (Light, Airy, High-Contrast Neutral + Semantic Accents)
  // ===========================================================================
  static const Color canvas = Color(0xFFF8FAFC); // Slate 50
  static const Color surface = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceSubtle = Color(0xFFF1F5F9); // Slate 100
  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color borderStrong = Color(0xFFCBD5E1); // Slate 300

  static const Color inkPrimary = Color(0xFF0F172A); // Slate 900
  static const Color inkSecondary = Color(0xFF475569); // Slate 600
  static const Color inkMuted = Color(0xFF94A3B8); // Slate 400

  // Accent khusus Audio (Indigo)
  static const Color audioAccent = Color(0xFF4F46E5);
  static const Color audioAccentSoft = Color(0xFFEEF2FF);
  static const Color audioAccentBorder = Color(0xFFC7D2FE);

  // Accent khusus Video (Sky)
  static const Color videoAccent = Color(0xFF0284C7);
  static const Color videoAccentSoft = Color(0xFFE0F2FE);
  static const Color videoAccentBorder = Color(0xFFBAE6FD);

  // Accent khusus Open-Source Maps (Emerald)
  static const Color mapAccent = Color(0xFF059669);
  static const Color mapAccentSoft = Color(0xFFECFDF5);
  static const Color mapAccentBorder = Color(0xFFA7F3D0);

  // Cinema Viewport (khusus layar video agar kontras maksimal)
  static const Color cinemaCanvas = Color(0xFF090D16);
  static const Color cinemaOverlay = Color(0xB3090D16);

  // Semantic Colors
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  // ===========================================================================
  // 2. SPACING SCALE
  // ===========================================================================
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 20.0;
  static const double spaceXxl = 24.0;

  // ===========================================================================
  // 3. BORDER RADIUS SCALE
  // ===========================================================================
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusPill = 999.0;

  // ===========================================================================
  // 4. TYPOGRAPHY SCALE
  // ===========================================================================
  static const TextStyle displayTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: inkPrimary,
    letterSpacing: -0.3,
    height: 1.25,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: inkPrimary,
    letterSpacing: -0.1,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: inkPrimary,
    height: 1.3,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: inkSecondary,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: inkMuted,
  );

  /// Menggunakan tabular figures agar durasi waktu (01:24 / 03:45) tidak bergeser saat berubah
  static const TextStyle monoTime = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: inkSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monoTimeLight = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // ===========================================================================
  // 5. FORMATTER HELPER
  // ===========================================================================
  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 359999);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      final hh = hours.toString().padLeft(2, '0');
      return '$hh:$mm:$ss';
    }
    return '$mm:$ss';
  }

  /// Format jarak dari meter ke tampilan bersih (contoh: 450 m / 2.4 km)
  static String formatDistance(double meters) {
    if (meters < 0) return '0 m';
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(km >= 100 ? 0 : 1)} km';
  }
}
