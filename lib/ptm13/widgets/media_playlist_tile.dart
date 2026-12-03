// File: lib/ptm13/widgets/media_playlist_tile.dart
// Item playlist seragam bergaya Clean Design System untuk Audio & Video

import 'package:flutter/material.dart';
import '../models/media_item_model.dart';
import '../theme/media_design_system.dart';
import 'media_surface_card.dart';

class MediaPlaylistTile extends StatelessWidget {
  final MediaItemModel item;
  final bool isSelected;
  final bool isPlaying;
  final Color accentColor;
  final Color accentSoftColor;
  final VoidCallback onTap;

  const MediaPlaylistTile({
    super.key,
    required this.item,
    required this.isSelected,
    required this.isPlaying,
    required this.accentColor,
    required this.accentSoftColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final leadingIcon = item.type == MediaType.audio
        ? (isSelected && isPlaying
            ? Icons.graphic_eq_rounded
            : Icons.music_note_rounded)
        : (isSelected && isPlaying
            ? Icons.play_circle_filled_rounded
            : Icons.movie_creation_outlined);

    return Material(
      color: isSelected ? accentSoftColor : MediaDesignSystem.surface,
      borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MediaDesignSystem.spaceMd,
            vertical: MediaDesignSystem.spaceMd,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
            border: Border.all(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.45)
                  : MediaDesignSystem.border,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected
                      ? accentColor
                      : MediaDesignSystem.surfaceSubtle,
                  borderRadius:
                      BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
                ),
                child: Icon(
                  leadingIcon,
                  color: isSelected
                      ? Colors.white
                      : MediaDesignSystem.inkSecondary,
                  size: 21,
                ),
              ),
              const SizedBox(width: MediaDesignSystem.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MediaDesignSystem.cardTitle.copyWith(
                        fontSize: 14,
                        color: isSelected
                            ? accentColor
                            : MediaDesignSystem.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.artistOrChannel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MediaDesignSystem.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MediaDesignSystem.spaceSm),
              MediaSourceBadge(
                label: item.sourceBadgeLabel,
                isLocalAsset: item.isLocalAsset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
