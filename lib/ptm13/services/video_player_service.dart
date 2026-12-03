// File: lib/ptm13/services/video_player_service.dart
// Abstraksi backend Video Player & implementasi konkret menggunakan package video_player

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/media_item_model.dart';

class VideoPlayerSnapshot {
  final bool isInitialized;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final double aspectRatio;
  final bool hasError;
  final String? errorDescription;

  const VideoPlayerSnapshot({
    this.isInitialized = false,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.aspectRatio = 16 / 9,
    this.hasError = false,
    this.errorDescription,
  });

  factory VideoPlayerSnapshot.fromValue(VideoPlayerValue value) {
    final ratio = (value.isInitialized && value.aspectRatio > 0)
        ? value.aspectRatio
        : (16 / 9);
    return VideoPlayerSnapshot(
      isInitialized: value.isInitialized,
      isPlaying: value.isPlaying,
      isBuffering: value.isBuffering,
      position: value.position,
      duration: value.duration,
      aspectRatio: ratio,
      hasError: value.hasError,
      errorDescription: value.errorDescription,
    );
  }
}

abstract class VideoPlayerBackend {
  Stream<VideoPlayerSnapshot> get onSnapshotChanged;
  VideoPlayerSnapshot get currentSnapshot;

  Future<void> load(
    MediaItemModel item, {
    required bool looping,
    required double volume,
    required double playbackSpeed,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration position);
  Future<void> setVolume(double volume);
  Future<void> setPlaybackSpeed(double speed);
  Future<void> setLooping(bool looping);
  Widget buildVideoSurface();
  Future<void> dispose();
}

/// Implementasi nyata VideoPlayerBackend berbasis package:video_player
class FlutterVideoPlayerService implements VideoPlayerBackend {
  VideoPlayerController? _controller;
  final StreamController<VideoPlayerSnapshot> _snapshotController =
      StreamController<VideoPlayerSnapshot>.broadcast();
  VideoPlayerSnapshot _currentSnapshot = const VideoPlayerSnapshot();
  bool _isDisposed = false;

  @override
  Stream<VideoPlayerSnapshot> get onSnapshotChanged =>
      _snapshotController.stream;

  @override
  VideoPlayerSnapshot get currentSnapshot => _currentSnapshot;

  void _handleControllerUpdate() {
    final controller = _controller;
    if (controller == null || _isDisposed) return;
    _currentSnapshot = VideoPlayerSnapshot.fromValue(controller.value);
    if (!_snapshotController.isClosed) {
      _snapshotController.add(_currentSnapshot);
    }
  }

  Future<void> _disposeCurrentController() async {
    final oldController = _controller;
    _controller = null;
    if (oldController != null) {
      oldController.removeListener(_handleControllerUpdate);
      await oldController.dispose();
    }
  }

  @override
  Future<void> load(
    MediaItemModel item, {
    required bool looping,
    required double volume,
    required double playbackSpeed,
  }) async {
    await _disposeCurrentController();
    _currentSnapshot = const VideoPlayerSnapshot();
    if (!_snapshotController.isClosed) {
      _snapshotController.add(_currentSnapshot);
    }

    final VideoPlayerController controller;
    if (item.sourceType == MediaSourceType.asset) {
      controller = VideoPlayerController.asset(item.sourcePath);
    } else {
      controller = VideoPlayerController.networkUrl(Uri.parse(item.sourcePath));
    }

    _controller = controller;
    controller.addListener(_handleControllerUpdate);

    await controller.initialize();
    await controller.setLooping(looping);
    await controller.setVolume(volume.clamp(0.0, 1.0));
    await controller.setPlaybackSpeed(playbackSpeed);

    _handleControllerUpdate();
  }

  @override
  Future<void> play() async {
    await _controller?.play();
  }

  @override
  Future<void> pause() async {
    await _controller?.pause();
  }

  @override
  Future<void> seekTo(Duration position) async {
    await _controller?.seekTo(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _controller?.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  Future<void> setPlaybackSpeed(double speed) async {
    await _controller?.setPlaybackSpeed(speed);
  }

  @override
  Future<void> setLooping(bool looping) async {
    await _controller?.setLooping(looping);
  }

  @override
  Widget buildVideoSurface() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return VideoPlayer(controller);
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
    await _disposeCurrentController();
    await _snapshotController.close();
  }
}
