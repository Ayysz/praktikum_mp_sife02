// File: lib/ptm13/widgets/media_controls_bar.dart
// Komponen slider durasi & kontrol pemutaran yang bersih dan responsif

import 'package:flutter/material.dart';
import '../theme/media_design_system.dart';

class MediaTimeSlider extends StatefulWidget {
  final Duration position;
  final Duration duration;
  final Color activeColor;
  final bool darkTheme;
  final ValueChanged<Duration> onSeek;

  const MediaTimeSlider({
    super.key,
    required this.position,
    required this.duration,
    required this.activeColor,
    required this.onSeek,
    this.darkTheme = false,
  });

  @override
  State<MediaTimeSlider> createState() => _MediaTimeSliderState();
}

class _MediaTimeSliderState extends State<MediaTimeSlider> {
  double? _dragValueMs;

  @override
  Widget build(BuildContext context) {
    final maxMs = widget.duration.inMilliseconds > 0
        ? widget.duration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = (_dragValueMs ?? widget.position.inMilliseconds.toDouble())
        .clamp(0.0, maxMs);
    final displayPosition = Duration(milliseconds: currentMs.round());

    final timeStyle = widget.darkTheme
        ? MediaDesignSystem.monoTimeLight
        : MediaDesignSystem.monoTime;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: widget.activeColor,
            inactiveTrackColor: widget.darkTheme
                ? Colors.white.withValues(alpha: 0.25)
                : MediaDesignSystem.border,
            thumbColor: widget.darkTheme ? Colors.white : widget.activeColor,
            overlayColor: widget.activeColor.withValues(alpha: 0.14),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
          ),
          child: Slider(
            value: currentMs,
            min: 0.0,
            max: maxMs,
            onChangeStart: (v) {
              setState(() => _dragValueMs = v);
            },
            onChanged: (v) {
              setState(() => _dragValueMs = v);
            },
            onChangeEnd: (v) {
              setState(() => _dragValueMs = null);
              widget.onSeek(Duration(milliseconds: v.round()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                MediaDesignSystem.formatDuration(displayPosition),
                style: timeStyle,
              ),
              Text(
                MediaDesignSystem.formatDuration(widget.duration),
                style: timeStyle.copyWith(
                  color: widget.darkTheme
                      ? Colors.white70
                      : MediaDesignSystem.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MediaPlaybackControls extends StatelessWidget {
  final bool isPlaying;
  final bool isLoading;
  final Color accentColor;
  final bool showPrevNext;
  final VoidCallback onPlayPause;
  final VoidCallback onSkipBackward;
  final VoidCallback onSkipForward;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const MediaPlaybackControls({
    super.key,
    required this.isPlaying,
    required this.isLoading,
    required this.accentColor,
    required this.onPlayPause,
    required this.onSkipBackward,
    required this.onSkipForward,
    this.showPrevNext = true,
    this.onPrevious,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showPrevNext)
          IconButton(
            tooltip: 'Sebelumnya',
            onPressed: onPrevious,
            icon: const Icon(Icons.skip_previous_rounded, size: 28),
            color: onPrevious != null
                ? MediaDesignSystem.inkPrimary
                : MediaDesignSystem.inkMuted,
          ),
        IconButton(
          tooltip: 'Mundur 10 detik',
          onPressed: onSkipBackward,
          icon: const Icon(Icons.replay_10_rounded, size: 26),
          color: MediaDesignSystem.inkPrimary,
        ),
        const SizedBox(width: MediaDesignSystem.spaceMd),
        Material(
          color: accentColor,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: isLoading ? null : onPlayPause,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 34,
                        color: Colors.white,
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: MediaDesignSystem.spaceMd),
        IconButton(
          tooltip: 'Maju 10 detik',
          onPressed: onSkipForward,
          icon: const Icon(Icons.forward_10_rounded, size: 26),
          color: MediaDesignSystem.inkPrimary,
        ),
        if (showPrevNext)
          IconButton(
            tooltip: 'Berikutnya',
            onPressed: onNext,
            icon: const Icon(Icons.skip_next_rounded, size: 28),
            color: onNext != null
                ? MediaDesignSystem.inkPrimary
                : MediaDesignSystem.inkMuted,
          ),
      ],
    );
  }
}

class MediaUtilityChipButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isActive;
  final Color activeColor;
  final Color activeBackground;
  final VoidCallback onTap;

  const MediaUtilityChipButton({
    super.key,
    required this.label,
    required this.activeColor,
    required this.activeBackground,
    required this.onTap,
    this.icon,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isActive ? activeColor : MediaDesignSystem.inkSecondary;
    final bg = isActive ? activeBackground : MediaDesignSystem.surfaceSubtle;
    final border = isActive
        ? activeColor.withValues(alpha: 0.35)
        : MediaDesignSystem.border;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(MediaDesignSystem.radiusPill),
      child: InkWell(
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusPill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MediaDesignSystem.radiusPill),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
