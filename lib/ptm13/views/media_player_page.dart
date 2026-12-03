// File: lib/ptm13/views/media_player_page.dart
// Halaman khusus Media Player Audio & Video (Clean Design System + MVVM) pada Pertemuan 13

import 'package:flutter/material.dart';
import '../models/media_item_model.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/audio_player_viewmodel.dart';
import '../viewmodels/video_player_viewmodel.dart';
import '../widgets/add_media_bottom_sheet.dart';
import 'audio_player_tab.dart';
import 'video_player_tab.dart';

class MediaPlayerPage extends StatefulWidget {
  final int initialTabIndex;
  final AudioPlayerViewModel? audioViewModel;
  final VideoPlayerViewModel? videoViewModel;

  const MediaPlayerPage({
    super.key,
    this.initialTabIndex = 0,
    this.audioViewModel,
    this.videoViewModel,
  });

  @override
  State<MediaPlayerPage> createState() => _MediaPlayerPageState();
}

class _MediaPlayerPageState extends State<MediaPlayerPage> {
  late final AudioPlayerViewModel _audioViewModel;
  late final VideoPlayerViewModel _videoViewModel;
  late final bool _ownsAudioViewModel;
  late final bool _ownsVideoViewModel;

  late int _activeTabIndex; // 0 = Audio, 1 = Video

  @override
  void initState() {
    super.initState();

    _activeTabIndex = widget.initialTabIndex.clamp(0, 1);
    _ownsAudioViewModel = widget.audioViewModel == null;
    _ownsVideoViewModel = widget.videoViewModel == null;

    _audioViewModel = widget.audioViewModel ??
        AudioPlayerViewModel(
          onWillPlay: () {
            // Pastikan video dijeda saat audio mulai diputar
            if (_videoViewModel.isPlaying) {
              _videoViewModel.pause();
            }
          },
        );

    _videoViewModel = widget.videoViewModel ??
        VideoPlayerViewModel(
          onWillPlay: () {
            // Pastikan audio dijeda saat video mulai diputar
            if (_audioViewModel.isPlaying) {
              _audioViewModel.pause();
            }
          },
        );

    _audioViewModel.initialize();
    _videoViewModel.initialize();
  }

  @override
  void dispose() {
    if (_ownsAudioViewModel) {
      _audioViewModel.dispose();
    }
    if (_ownsVideoViewModel) {
      _videoViewModel.dispose();
    }
    super.dispose();
  }

  void _switchTab(int index) {
    if (_activeTabIndex == index) return;

    // Auto-pause media pada tab yang ditinggalkan agar suara tidak bertabrakan
    if (index == 0) {
      _videoViewModel.pause();
    } else {
      _audioViewModel.pause();
    }

    setState(() {
      _activeTabIndex = index;
    });
  }

  Future<void> _handleAddCustomMedia() async {
    final result = await showAddMediaBottomSheet(
      context,
      initialType: _activeTabIndex == 0 ? MediaType.audio : MediaType.video,
    );

    if (result == null || !mounted) return;

    if (result.type == MediaType.audio) {
      await _audioViewModel.addCustomAudio(
        title: result.title,
        url: result.url,
        artist: result.creator,
      );
      _switchTab(0);
    } else {
      await _videoViewModel.addCustomVideo(
        title: result.title,
        url: result.url,
        channel: result.creator,
      );
      _switchTab(1);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${result.title}" berhasil ditambahkan ke playlist '
          '${result.type == MediaType.audio ? 'Audio' : 'Video'}.',
        ),
        backgroundColor: MediaDesignSystem.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAudioTab = _activeTabIndex == 0;

    return Scaffold(
      backgroundColor: MediaDesignSystem.canvas,
      appBar: AppBar(
        backgroundColor: MediaDesignSystem.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: MediaDesignSystem.border),
        ),
        title: Row(
          children: [
            const Flexible(
              child: Text(
                'Media Player',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: MediaDesignSystem.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isAudioTab
                    ? MediaDesignSystem.audioAccentSoft
                    : MediaDesignSystem.videoAccentSoft,
                borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm),
              ),
              child: Text(
                'MVVM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isAudioTab
                      ? MediaDesignSystem.audioAccent
                      : MediaDesignSystem.videoAccent,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah URL Media',
            onPressed: _handleAddCustomMedia,
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: MediaDesignSystem.inkPrimary,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Clean 2-Tab Segmented Switcher (Audio Player | Video Player)
          Container(
            color: MediaDesignSystem.surface,
            padding: const EdgeInsets.fromLTRB(
              MediaDesignSystem.spaceLg,
              MediaDesignSystem.spaceMd,
              MediaDesignSystem.spaceLg,
              MediaDesignSystem.spaceMd,
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: MediaDesignSystem.surfaceSubtle,
                borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                border: Border.all(color: MediaDesignSystem.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentItem(
                      label: 'Audio Player',
                      icon: Icons.headphones_rounded,
                      isSelected: _activeTabIndex == 0,
                      accentColor: MediaDesignSystem.audioAccent,
                      onTap: () => _switchTab(0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _SegmentItem(
                      label: 'Video Player',
                      icon: Icons.smart_display_rounded,
                      isSelected: _activeTabIndex == 1,
                      accentColor: MediaDesignSystem.videoAccent,
                      onTap: () => _switchTab(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: MediaDesignSystem.border),

          // Konten Tab dengan IndexedStack agar state Audio & Video terjaga
          Expanded(
            child: IndexedStack(
              index: _activeTabIndex,
              children: [
                AudioPlayerTab(viewModel: _audioViewModel),
                VideoPlayerTab(viewModel: _videoViewModel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  const _SegmentItem({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? MediaDesignSystem.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
            border: isSelected
                ? Border.all(color: MediaDesignSystem.border)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? accentColor
                    : MediaDesignSystem.inkSecondary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? accentColor
                        : MediaDesignSystem.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
