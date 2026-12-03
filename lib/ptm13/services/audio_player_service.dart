// File: lib/ptm13/services/audio_player_service.dart
// Abstraksi backend Audio Player & implementasi konkret menggunakan package audioplayers

import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../models/media_item_model.dart';

enum AudioPlaybackState {
  idle,
  playing,
  paused,
  stopped,
  completed,
}

abstract class AudioPlayerBackend {
  Stream<Duration> get onDurationChanged;
  Stream<Duration> get onPositionChanged;
  Stream<AudioPlaybackState> get onStateChanged;
  Stream<void> get onComplete;

  Future<void> setSource(MediaItemModel item);
  Future<void> play(MediaItemModel item);
  Future<void> resume();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> setPlaybackRate(double rate);
  Future<void> setLooping(bool looping);
  Future<void> dispose();
}

/// Implementasi nyata AudioPlayerBackend berbasis package:audioplayers
class AudioPlayersService implements AudioPlayerBackend {
  final AudioPlayer _player;

  AudioPlayersService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  Source _buildSource(MediaItemModel item) {
    if (item.sourceType == MediaSourceType.asset) {
      // AssetSource pada audioplayers otomatis menambahkan prefix 'assets/'
      final normalized = item.sourcePath.startsWith('assets/')
          ? item.sourcePath.substring('assets/'.length)
          : item.sourcePath;
      return AssetSource(normalized);
    }
    return UrlSource(item.sourcePath);
  }

  AudioPlaybackState _mapState(PlayerState state) {
    switch (state) {
      case PlayerState.playing:
        return AudioPlaybackState.playing;
      case PlayerState.paused:
        return AudioPlaybackState.paused;
      case PlayerState.stopped:
        return AudioPlaybackState.stopped;
      case PlayerState.completed:
        return AudioPlaybackState.completed;
      case PlayerState.disposed:
        return AudioPlaybackState.idle;
    }
  }

  @override
  Stream<Duration> get onDurationChanged => _player.onDurationChanged;

  @override
  Stream<Duration> get onPositionChanged => _player.onPositionChanged;

  @override
  Stream<AudioPlaybackState> get onStateChanged =>
      _player.onPlayerStateChanged.map(_mapState);

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Future<void> setSource(MediaItemModel item) async {
    await _player.setSource(_buildSource(item));
  }

  @override
  Future<void> play(MediaItemModel item) async {
    await _player.play(_buildSource(item));
  }

  @override
  Future<void> resume() async {
    await _player.resume();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  Future<void> setPlaybackRate(double rate) async {
    await _player.setPlaybackRate(rate);
  }

  @override
  Future<void> setLooping(bool looping) async {
    await _player.setReleaseMode(looping ? ReleaseMode.loop : ReleaseMode.stop);
  }

  @override
  Future<void> dispose() async {
    await _player.dispose();
  }
}
