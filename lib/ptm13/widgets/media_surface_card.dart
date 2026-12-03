// File: lib/ptm13/widgets/media_surface_card.dart
// Komponen dasar Clean Design System: Surface Card, Status Pill, Source Badge, & Error Banner

import 'package:flutter/material.dart';
import '../theme/media_design_system.dart';

class MediaSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;

  const MediaSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(MediaDesignSystem.spaceLg),
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = MediaDesignSystem.radiusLg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? MediaDesignSystem.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? MediaDesignSystem.border,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

class MediaStatusPill extends StatelessWidget {
  final String label;
  final Color accentColor;
  final Color backgroundColor;
  final IconData? icon;
  final bool showPulseDot;

  const MediaStatusPill({
    super.key,
    required this.label,
    required this.accentColor,
    required this.backgroundColor,
    this.icon,
    this.showPulseDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusPill),
        border: Border.all(color: accentColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulseDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 13, color: accentColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accentColor,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class MediaSourceBadge extends StatelessWidget {
  final String label;
  final bool isLocalAsset;

  const MediaSourceBadge({
    super.key,
    required this.label,
    required this.isLocalAsset,
  });

  @override
  Widget build(BuildContext context) {
    final color = isLocalAsset
        ? MediaDesignSystem.success
        : MediaDesignSystem.inkSecondary;
    final bg = isLocalAsset
        ? MediaDesignSystem.successSoft
        : MediaDesignSystem.surfaceSubtle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLocalAsset ? Icons.offline_pin_rounded : Icons.language_rounded,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class MediaErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const MediaErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MediaDesignSystem.spaceMd),
      decoration: BoxDecoration(
        color: MediaDesignSystem.dangerSoft,
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
        border: Border.all(
          color: MediaDesignSystem.danger.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: MediaDesignSystem.danger,
            size: 20,
          ),
          const SizedBox(width: MediaDesignSystem.spaceSm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                color: MediaDesignSystem.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: MediaDesignSystem.danger,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              visualDensity: VisualDensity.compact,
            ),
            child: const Text(
              'Coba Lagi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
