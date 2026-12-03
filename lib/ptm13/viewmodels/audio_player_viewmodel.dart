// File: lib/ptm13/viewmodels/audio_player_viewmodel.dart
// ViewModel MVVM untuk Audio Player menggunakan ChangeNotifier

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/media_item_model.dart';
import '../services/audio_player_service.dart';
import '../services/media_repository.dart';

class AudioPlayerViewModel extends ChangeNotifier {
  static const List<double> speedOptions = [0.75, 1.0, 1.25, 1.5, 2.0];

  final AudioPlayerBackend _backend;
  final MediaRepository _repository;
  final VoidCallback? onWillPlay;

  late List<MediaItemModel> _playlist;
  int _currentIndex = 0;
  AudioPlaybackState _playbackState = AudioPlaybackState.idle;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _volume = 1.0;
  double _lastNonZeroVolume = 1.0;
  double _playbackSpeed = 1.0;
  bool _isLooping = false;
  bool _isLoading = false;
  bool _hasPreparedSource = false;
  String? _errorMessage;
  bool _isDisposed = false;

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  AudioPlayerViewModel({
    AudioPlayerBackend? backend,
    MediaRepository? repository,
    this.onWillPlay,
  })  : _backend = backend ?? AudioPlayersService(),
        _repository = repository ?? const MediaRepository() {
    _playlist = List<MediaItemModel>.from(_repository.getInitialAudioList());
    _bindStreams();
  }

  // ===========================================================================
  // GETTERS
  // ===========================================================================
  List<MediaItemModel> get playlist => List.unmodifiable(_playlist);
  int get currentIndex => _currentIndex;
  MediaItemModel? get currentTrack =>
      _playlist.isNotEmpty && _currentIndex < _playlist.length
          ? _playlist[_currentIndex]
          : null;

  AudioPlaybackState get playbackState => _playbackState;
  bool get isPlaying => _playbackState == AudioPlaybackState.playing;
  bool get isPaused => _playbackState == AudioPlaybackState.paused;
  bool get isCompleted => _playbackState == AudioPlaybackState.completed;
  bool get isLoading => _isLoading;

  Duration get position => _position;
  Duration get duration => _duration;
  double get progress {
    if (_duration.inMilliseconds <= 0) return 0.0;
    return (_position.inMilliseconds / _duration.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  double get volume => _volume;
  bool get isMuted => _volume <= 0.001;
  double get playbackSpeed => _playbackSpeed;
  bool get isLooping => _isLooping;
  String? get errorMessage => _errorMessage;
  bool get hasNext => _playlist.length > 1;
  bool get hasPrevious => _playlist.length > 1;

  String get statusLabel {
    if (_errorMessage != null) return 'Error';
    if (_isLoading) return 'Memuat...';
    switch (_playbackState) {
      case AudioPlaybackState.playing:
        return 'Memutar';
      case AudioPlaybackState.paused:
        return 'Dijeda';
      case AudioPlaybackState.completed:
        return 'Selesai';
      case AudioPlaybackState.stopped:
      case AudioPlaybackState.idle:
        return 'Siap Diputar';
    }
  }

  // ===========================================================================
  // INISIALISASI & STREAM BINDING
  // ===========================================================================
  void _bindStreams() {
    _subscriptions.add(
      _backend.onDurationChanged.listen((d) {
        _duration = d;
        _safeNotify();
      }),
    );

    _subscriptions.add(
      _backend.onPositionChanged.listen((p) {
        _position = p;
        _safeNotify();
      }),
    );

    _subscriptions.add(
      _backend.onStateChanged.listen((state) {
        _playbackState = state;
        if (state == AudioPlaybackState.playing) {
          _isLoading = false;
        }
        _safeNotify();
      }),
    );

    _subscriptions.add(
      _backend.onComplete.listen((_) {
        if (!_isLooping) {
          _playbackState = AudioPlaybackState.completed;
          _position = _duration;
          _safeNotify();
        }
      }),
    );
  }

  Future<void> initialize() async {
    final track = currentTrack;
    if (track == null) return;

    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await _backend.setLooping(_isLooping);
      await _backend.setVolume(_volume);
      await _backend.setPlaybackRate(_playbackSpeed);
      await _backend.setSource(track);
      _hasPreparedSource = true;
    } catch (e) {
      _errorMessage = 'Gagal menyiapkan audio: ${_cleanError(e)}';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  // ===========================================================================
  // AKSI PEMUTARAN AUDIO
  // ===========================================================================
  Future<void> selectTrack(int index, {bool autoPlay = true}) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    _position = Duration.zero;
    _duration = Duration.zero;
    _errorMessage = null;
    _hasPreparedSource = false;
    _isLoading = true;
    _safeNotify();

    try {
      await _backend.stop();
      final track = _playlist[_currentIndex];
      if (autoPlay) {
        onWillPlay?.call();
        await _backend.play(track);
        await _backend.setPlaybackRate(_playbackSpeed);
        await _backend.setVolume(_volume);
        await _backend.setLooping(_isLooping);
        _hasPreparedSource = true;
      } else {
        await _backend.setSource(track);
        _hasPreparedSource = true;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat audio: ${_cleanError(e)}';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<void> play() async {
    final track = currentTrack;
    if (track == null) return;

    onWillPlay?.call();
    _errorMessage = null;
    _isLoading = true;
    _safeNotify();

    try {
      if (_hasPreparedSource && _playbackState == AudioPlaybackState.paused) {
        await _backend.resume();
      } else {
        if (_playbackState == AudioPlaybackState.completed) {
          _position = Duration.zero;
        }
        await _backend.play(track);
        await _backend.setPlaybackRate(_playbackSpeed);
        await _backend.setVolume(_volume);
        await _backend.setLooping(_isLooping);
        _hasPreparedSource = true;
      }
    } catch (e) {
      _errorMessage = 'Gagal memutar audio: ${_cleanError(e)}';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<void> pause() async {
    if (!isPlaying) return;
    try {
      await _backend.pause();
    } catch (e) {
      _errorMessage = 'Gagal menjeda audio: ${_cleanError(e)}';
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

  Future<void> stop() async {
    try {
      await _backend.stop();
      _position = Duration.zero;
      _playbackState = AudioPlaybackState.stopped;
      _hasPreparedSource = false;
      _safeNotify();
    } catch (e) {
      _errorMessage = 'Gagal menghentikan audio: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> seek(Duration target) async {
    final clampedMs = _duration.inMilliseconds > 0
        ? target.inMilliseconds.clamp(0, _duration.inMilliseconds)
        : target.inMilliseconds.clamp(0, 359999000);
    final clamped = Duration(milliseconds: clampedMs);

    _position = clamped;
    _safeNotify();

    try {
      await _backend.seek(clamped);
    } catch (e) {
      _errorMessage = 'Gagal memindahkan posisi audio: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> skipForward([Duration step = const Duration(seconds: 10)]) async {
    await seek(_position + step);
  }

  Future<void> skipBackward([Duration step = const Duration(seconds: 10)]) async {
    await seek(_position - step);
  }

  Future<void> nextTrack() async {
    if (_playlist.isEmpty) return;
    final nextIndex = (_currentIndex + 1) % _playlist.length;
    await selectTrack(nextIndex, autoPlay: true);
  }

  Future<void> previousTrack() async {
    if (_playlist.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    final prevIndex = (_currentIndex - 1 + _playlist.length) % _playlist.length;
    await selectTrack(prevIndex, autoPlay: true);
  }

  Future<void> setVolume(double value) async {
    final clamped = value.clamp(0.0, 1.0);
    _volume = clamped;
    if (clamped > 0.01) {
      _lastNonZeroVolume = clamped;
    }
    _safeNotify();

    try {
      await _backend.setVolume(clamped);
    } catch (e) {
      _errorMessage = 'Gagal mengatur volume: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> toggleMute() async {
    if (isMuted) {
      await setVolume(_lastNonZeroVolume > 0.05 ? _lastNonZeroVolume : 1.0);
    } else {
      _lastNonZeroVolume = _volume;
      await setVolume(0.0);
    }
  }

  Future<void> cyclePlaybackSpeed() async {
    final idx = speedOptions.indexOf(_playbackSpeed);
    final nextSpeed = speedOptions[(idx + 1) % speedOptions.length];
    _playbackSpeed = nextSpeed;
    _safeNotify();

    try {
      await _backend.setPlaybackRate(nextSpeed);
    } catch (e) {
      _errorMessage = 'Gagal mengubah kecepatan putar: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> toggleLoop() async {
    _isLooping = !_isLooping;
    _safeNotify();

    try {
      await _backend.setLooping(_isLooping);
    } catch (e) {
      _errorMessage = 'Gagal mengubah mode pengulangan: ${_cleanError(e)}';
      _safeNotify();
    }
  }

  Future<void> addCustomAudio({
    required String title,
    required String url,
    String artist = 'Streaming Kustom',
  }) async {
    final item = MediaItemModel(
      id: 'audio-custom-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: url.trim(),
      artistOrChannel: artist.trim().isEmpty ? 'Streaming Kustom' : artist.trim(),
      type: MediaType.audio,
      sourceType: MediaSourceType.network,
      sourcePath: url.trim(),
      category: 'Kustom',
    );
    _playlist = [..._playlist, item];
    _safeNotify();
  }

  Future<void> retry() async {
    await selectTrack(_currentIndex, autoPlay: false);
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
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _backend.dispose();
    super.dispose();
  }
}
