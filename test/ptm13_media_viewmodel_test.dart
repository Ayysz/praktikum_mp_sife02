import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/models/media_item_model.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/services/audio_player_service.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/services/video_player_service.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/theme/media_design_system.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/audio_player_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/video_player_viewmodel.dart';

class FakeAudioPlayerBackend implements AudioPlayerBackend {
  final StreamController<Duration> durationController =
      StreamController<Duration>.broadcast();
  final StreamController<Duration> positionController =
      StreamController<Duration>.broadcast();
  final StreamController<AudioPlaybackState> stateController =
      StreamController<AudioPlaybackState>.broadcast();
  final StreamController<void> completeController =
      StreamController<void>.broadcast();

  MediaItemModel? lastSource;
  Duration lastSeek = Duration.zero;
  double lastVolume = 1.0;
  double lastRate = 1.0;
  bool lastLooping = false;
  bool throwOnPlay = false;
  int pauseCalls = 0;

  @override
  Stream<Duration> get onDurationChanged => durationController.stream;

  @override
  Stream<Duration> get onPositionChanged => positionController.stream;

  @override
  Stream<AudioPlaybackState> get onStateChanged => stateController.stream;

  @override
  Stream<void> get onComplete => completeController.stream;

  @override
  Future<void> setSource(MediaItemModel item) async {
    lastSource = item;
    durationController.add(const Duration(seconds: 42));
  }

  @override
  Future<void> play(MediaItemModel item) async {
    if (throwOnPlay) {
      throw Exception('Audio gagal diputar');
    }
    lastSource = item;
    durationController.add(const Duration(seconds: 42));
    stateController.add(AudioPlaybackState.playing);
  }

  @override
  Future<void> resume() async {
    stateController.add(AudioPlaybackState.playing);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    stateController.add(AudioPlaybackState.paused);
  }

  @override
  Future<void> stop() async {
    stateController.add(AudioPlaybackState.stopped);
    positionController.add(Duration.zero);
  }

  @override
  Future<void> seek(Duration position) async {
    lastSeek = position;
    positionController.add(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
  }

  @override
  Future<void> setPlaybackRate(double rate) async {
    lastRate = rate;
  }

  @override
  Future<void> setLooping(bool looping) async {
    lastLooping = looping;
  }

  @override
  Future<void> dispose() async {
    await durationController.close();
    await positionController.close();
    await stateController.close();
    await completeController.close();
  }
}

class FakeVideoPlayerBackend implements VideoPlayerBackend {
  final StreamController<VideoPlayerSnapshot> snapshotController =
      StreamController<VideoPlayerSnapshot>.broadcast();
  VideoPlayerSnapshot _snapshot = const VideoPlayerSnapshot();

  MediaItemModel? lastLoaded;
  double lastVolume = 1.0;
  double lastSpeed = 1.0;
  bool lastLooping = false;
  bool throwOnLoad = false;
  int pauseCalls = 0;

  void _emit(VideoPlayerSnapshot next) {
    _snapshot = next;
    if (!snapshotController.isClosed) {
      snapshotController.add(next);
    }
  }

  @override
  Stream<VideoPlayerSnapshot> get onSnapshotChanged => snapshotController.stream;

  @override
  VideoPlayerSnapshot get currentSnapshot => _snapshot;

  @override
  Future<void> load(
    MediaItemModel item, {
    required bool looping,
    required double volume,
    required double playbackSpeed,
  }) async {
    if (throwOnLoad) {
      throw Exception('Video rusak');
    }
    lastLoaded = item;
    lastLooping = looping;
    lastVolume = volume;
    lastSpeed = playbackSpeed;

    _emit(
      const VideoPlayerSnapshot(
        isInitialized: true,
        isPlaying: false,
        position: Duration.zero,
        duration: Duration(seconds: 30),
        aspectRatio: 16 / 9,
      ),
    );
  }

  @override
  Future<void> play() async {
    _emit(
      VideoPlayerSnapshot(
        isInitialized: _snapshot.isInitialized,
        isPlaying: true,
        position: _snapshot.position,
        duration: _snapshot.duration,
        aspectRatio: _snapshot.aspectRatio,
      ),
    );
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    _emit(
      VideoPlayerSnapshot(
        isInitialized: _snapshot.isInitialized,
        isPlaying: false,
        position: _snapshot.position,
        duration: _snapshot.duration,
        aspectRatio: _snapshot.aspectRatio,
      ),
    );
  }

  @override
  Future<void> seekTo(Duration position) async {
    _emit(
      VideoPlayerSnapshot(
        isInitialized: _snapshot.isInitialized,
        isPlaying: _snapshot.isPlaying,
        position: position,
        duration: _snapshot.duration,
        aspectRatio: _snapshot.aspectRatio,
      ),
    );
  }

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
  }

  @override
  Future<void> setPlaybackSpeed(double speed) async {
    lastSpeed = speed;
  }

  @override
  Future<void> setLooping(bool looping) async {
    lastLooping = looping;
  }

  @override
  Widget buildVideoSurface() => const ColoredBox(color: Colors.black);

  @override
  Future<void> dispose() async {
    await snapshotController.close();
  }
}

void main() {
  group('MediaDesignSystem.formatDuration', () {
    test('formats minutes/seconds and hours/minutes/seconds cleanly', () {
      expect(MediaDesignSystem.formatDuration(Duration.zero), '00:00');
      expect(MediaDesignSystem.formatDuration(const Duration(seconds: 65)), '01:05');
      expect(
        MediaDesignSystem.formatDuration(const Duration(hours: 1, minutes: 2, seconds: 9)),
        '01:02:09',
      );
    });
  });

  group('AudioPlayerViewModel', () {
    late FakeAudioPlayerBackend backend;
    late AudioPlayerViewModel viewModel;

    setUp(() {
      backend = FakeAudioPlayerBackend();
      viewModel = AudioPlayerViewModel(backend: backend);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('loads local asset well-well-well-family-guy.mp3 as default track', () async {
      await viewModel.initialize();

      expect(viewModel.playlist.length, 1);
      expect(viewModel.currentTrack?.sourcePath, 'assets/well-well-well-family-guy.mp3');
      expect(viewModel.currentTrack?.isLocalAsset, isTrue);
      expect(backend.lastSource?.sourcePath, 'assets/well-well-well-family-guy.mp3');
    });

    test('supports play, pause, seek, skip +/-10s, speed, loop, mute, and custom track', () async {
      await viewModel.initialize();
      await Future<void>.delayed(Duration.zero);

      await viewModel.play();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.isPlaying, isTrue);
      expect(viewModel.statusLabel, 'Memutar');

      await viewModel.seek(const Duration(seconds: 15));
      expect(viewModel.position, const Duration(seconds: 15));

      await viewModel.skipForward();
      expect(viewModel.position, const Duration(seconds: 25));

      await viewModel.skipBackward();
      expect(viewModel.position, const Duration(seconds: 15));

      await viewModel.cyclePlaybackSpeed();
      expect(viewModel.playbackSpeed, 1.25);
      expect(backend.lastRate, 1.25);

      await viewModel.toggleLoop();
      expect(viewModel.isLooping, isTrue);
      expect(backend.lastLooping, isTrue);

      await viewModel.toggleMute();
      expect(viewModel.isMuted, isTrue);
      expect(backend.lastVolume, 0.0);

      await viewModel.toggleMute();
      expect(viewModel.isMuted, isFalse);
      expect(backend.lastVolume, 1.0);

      await viewModel.pause();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.isPaused, isTrue);

      await viewModel.addCustomAudio(
        title: 'Custom Audio',
        url: 'https://example.com/demo.mp3',
      );
      expect(viewModel.playlist.length, 2);
      expect(viewModel.playlist.last.isNetwork, isTrue);
    });

    test('captures error message when backend play throws', () async {
      await viewModel.initialize();
      backend.throwOnPlay = true;

      await viewModel.play();

      expect(viewModel.errorMessage, contains('Audio gagal diputar'));
      expect(viewModel.statusLabel, 'Error');
    });
  });

  group('VideoPlayerViewModel', () {
    late FakeVideoPlayerBackend backend;
    late VideoPlayerViewModel viewModel;

    setUp(() {
      backend = FakeVideoPlayerBackend();
      viewModel = VideoPlayerViewModel(backend: backend);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('loads local asset boxing-cat.mp4 as default video', () async {
      await viewModel.initialize();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.playlist.length, 1);
      expect(viewModel.currentVideo?.sourcePath, 'assets/boxing-cat.mp4');
      expect(viewModel.currentVideo?.isLocalAsset, isTrue);
      expect(viewModel.isInitialized, isTrue);
      expect(backend.lastLoaded?.sourcePath, 'assets/boxing-cat.mp4');
    });

    test('supports play, pause, seek, skip, mute, speed, loop, and custom video', () async {
      await viewModel.initialize();
      await Future<void>.delayed(Duration.zero);

      await viewModel.play();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.isPlaying, isTrue);

      await viewModel.seek(const Duration(seconds: 12));
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.position, const Duration(seconds: 12));

      await viewModel.skipForward();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.position, const Duration(seconds: 22));

      await viewModel.skipBackward();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.position, const Duration(seconds: 12));

      await viewModel.toggleMute();
      expect(viewModel.isMuted, isTrue);
      expect(backend.lastVolume, 0.0);

      await viewModel.cyclePlaybackSpeed();
      expect(viewModel.playbackSpeed, 1.25);
      expect(backend.lastSpeed, 1.25);

      await viewModel.toggleLoop();
      expect(viewModel.isLooping, isTrue);
      expect(backend.lastLooping, isTrue);

      await viewModel.pause();
      await Future<void>.delayed(Duration.zero);
      expect(viewModel.isPlaying, isFalse);

      await viewModel.addCustomVideo(
        title: 'Custom Video',
        url: 'https://example.com/clip.mp4',
      );
      expect(viewModel.playlist.length, 2);
      expect(viewModel.playlist.last.isNetwork, isTrue);
    });

    test('captures error message when video fails to load', () async {
      backend.throwOnLoad = true;
      await viewModel.initialize();

      expect(viewModel.errorMessage, contains('Video rusak'));
      expect(viewModel.statusLabel, 'Error');
    });
  });
}
