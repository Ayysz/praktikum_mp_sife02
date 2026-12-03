// File: lib/ptm13/viewmodels/video_player_viewmodel.dart
// ViewModel MVVM untuk Video Player menggunakan ChangeNotifier

import 'dart:async';
import 'package:flutter/widgets.dart';
import '../models/media_item_model.dart';
import '../services/media_repository.dart';
import '../services/video_player_service.dart';

class VideoPlayerViewModel extends ChangeNotifier {
  static const List<double> speedOptions = [0.75, 1.0, 1.25, 1.5, 2.0];

  final VideoPlayerBackend _backend;
  final MediaRepository _repository;
  final VoidCallback? onWillPlay;

  late List<MediaItemModel> _playlist;
  int _currentIndex = 0;
  VideoPlayerSnapshot _snapshot = const VideoPlayerSnapshot();
  bool _isLoading = false;
  bool _isMuted = false;
  double _playbackSpeed = 1.0;
  bool _isLooping = false;
  bool _showControls = true;
  String? _errorMessage;
  bool _isDisposed = false;

  StreamSubscription<VideoPlayerSnapshot>? _snapshotSub;
  Timer? _hideControlsTimer;

  VideoPlayerViewModel({
    VideoPlayerBackend? backend,
    MediaRepository? repository,
    this.onWillPlay,
  })  : _backend = backend ?? FlutterVideoPlayerService(),
        _repository = repository ?? const MediaRepository() {
    _playlist = List<MediaItemModel>.from(_repository.getInitialVideoList());
    _snapshot = _backend.currentSnapshot;
    _snapshotSub = _backend.onSnapshotChanged.listen(_onSnapshotUpdate);
  }

  // ===========================================================================
  // GETTERS
  // ===========================================================================
  List<MediaItemModel> get playlist => List.unmodifiable(_playlist);
  int get currentIndex => _currentIndex;
  MediaItemModel? get currentVideo =>
      _playlist.isNotEmpty && _currentIndex < _playlist.length
          ? _playlist[_currentIndex]
          : null;

  bool get isInitialized => _snapshot.isInitialized;
  bool get isPlaying => _snapshot.isPlaying;
  bool get isBuffering => _snapshot.isBuffering;
  bool get isLoading => _isLoading;

  Duration get position => _snapshot.position;
  Duration get duration => _snapshot.duration;
  double get aspectRatio => _snapshot.aspectRatio;

  double get progress {
    if (duration.inMilliseconds <= 0) return 0.0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  bool get isMuted => _isMuted;
  double get playbackSpeed => _playbackSpeed;
  bool get isLooping => _isLooping;
  bool get showControls => _showControls;
  String? get errorMessage => _errorMessage ?? _snapshot.errorDescription;
  bool get hasMultipleVideos => _playlist.length > 1;

  String get statusLabel {
    if (errorMessage != null) return 'Error';
    if (_isLoading || !isInitialized) return 'Memuat...';
    if (isBuffering) return 'Buffering';
    if (isPlaying) return 'Memutar';
    if (duration > Duration.zero && position >= duration) return 'Selesai';
    return 'Dijeda';
  }

  Widget buildVideoSurface() => _backend.buildVideoSurface();

  // ===========================================================================
  // STREAM LISTENER & AUTO-HIDE CONTROLS
  // ===========================================================================
  void _onSnapshotUpdate(VideoPlayerSnapshot next) {
    final wasPlaying = _snapshot.isPlaying;
    _snapshot = next;
    if (next.hasError && next.errorDescription != null) {
      _errorMessage = next.errorDescription;
    }
    if (!next.isPlaying && wasPlaying) {
      // Tampilkan kontrol kembali ketika video dijeda atau selesai
      _hideControlsTimer?.cancel();
      _showControls = true;
    }
    _safeNotify();
  }

  void _scheduleAutoHideControls() {
    _hideControlsTimer?.cancel();
    if (!isPlaying) return;
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (!_isDisposed && isPlaying) {
        _showControls = false;
        _safeNotify();
      }
    });
  }

  void toggleControlsVisibility() {
    _showControls = !_showControls;
    _safeNotify();
    if (_showControls && isPlaying) {
      _scheduleAutoHideControls();
    } else {
      _hideControlsTimer?.cancel();
    }
  }

  void showControlsTemporarily() {
    _showControls = true;
    _safeNotify();
    _scheduleAutoHideControls();
  }

  // ===========================================================================
  // INISIALISASI & KONTROL VIDEO
  // ===========================================================================
  Future<void> initialize() async {
    if (_playlist.isEmpty) return;
    await selectVideo(_currentIndex, autoPlay: false);
  }

  Future<void> selectVideo(int index, {bool autoPlay = false}) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    _isLoading = true;
    _errorMessage = null;
    _showControls = true;
    _hideControlsTimer?.cancel();
    _safeNotify();

    try {
      final item = _playlist[_currentIndex];
      await _backend.load(
        item,
        looping: _isLooping,
        volume: _isMuted ? 0.0 : 1.0,
        playbackSpeed: _playbackSpeed,
      );
      if (autoPlay) {
        await play();
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat video: ${_cleanError(e)}';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<void> play() async {
    if (!isInitialized) return;
    onWillPlay?.call();
    _errorMessage = null;

    try {
      // Jika video sudah di akhir, ulang dari detik ke-0
      if (duration > Duration.zero && position >= duration) {
        await _backend.seekTo(Duration.zero);
      }
      await _backend.play();
      _scheduleAutoHideControls();
    } catch (e) {
      _errorMessage = 'Gagal memutar video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> pause() async {
    if (!isPlaying) return;
    _hideControlsTimer?.cancel();
    try {
      await _backend.pause();
      _showControls = true;
      _safeNotify();
    } catch (e) {
      _errorMessage = 'Gagal menjeda video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration target) async {
    if (!isInitialized) return;
    final clampedMs = duration.inMilliseconds > 0
        ? target.inMilliseconds.clamp(0, duration.inMilliseconds)
        : target.inMilliseconds.clamp(0, 359999000);
    final clamped = Duration(milliseconds: clampedMs);

    try {
      await _backend.seekTo(clamped);
      showControlsTemporarily();
    } catch (e) {
      _errorMessage = 'Gagal memindahkan posisi video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> skipForward([Duration step = const Duration(seconds: 10)]) async {
    await seek(position + step);
  }

  Future<void> skipBackward([Duration step = const Duration(seconds: 10)]) async {
    await seek(position - step);
  }

  Future<void> nextVideo() async {
    if (_playlist.isEmpty) return;
    final nextIndex = (_currentIndex + 1) % _playlist.length;
    await selectVideo(nextIndex, autoPlay: true);
  }

  Future<void> previousVideo() async {
    if (_playlist.isEmpty) return;
    final prevIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await selectVideo(prevIndex, autoPlay: true);
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    _safeNotify();
    try {
      await _backend.setVolume(_isMuted ? 0.0 : 1.0);
    } catch (e) {
      _errorMessage = 'Gagal mengubah suara video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> cyclePlaybackSpeed() async {
    final idx = speedOptions.indexOf(_playbackSpeed);
    final nextSpeed = speedOptions[(idx + 1) % speedOptions.length];
    _playbackSpeed = nextSpeed;
    _safeNotify();
    try {
      await _backend.setPlaybackSpeed(nextSpeed);
    } catch (e) {
      _errorMessage = 'Gagal mengubah kecepatan video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> toggleLoop() async {
    _isLooping = !_isLooping;
    _safeNotify();
    try {
      await _backend.setLooping(_isLooping);
    } catch (e) {
      _errorMessage = 'Gagal mengubah mode pengulangan video: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> addCustomVideo({
    required String title,
    required String url,
    String channel = 'Streaming Kustom',
  }) async {
    final item = MediaItemModel(
      id: 'video-custom-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: url.trim(),
      artistOrChannel: channel.trim().isEmpty ? 'Streaming Kustom' : channel.trim(),
      type: MediaType.video,
      sourceType: MediaSourceType.network,
      sourcePath: url.trim(),
      category: 'Kustom',
    );
    _playlist = [..._playlist, item];
    _safeNotify();
  }

  Future<void> retry() async {
    await selectVideo(_currentIndex, autoPlay: false);
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _hideControlsTimer?.cancel();
    _snapshotSub?.cancel();
    _backend.dispose();
    super.dispose();
  }
}
