// File: lib/ptm13/services/media_repository.dart
// Repository penyedia daftar media preset (aset lokal utama) dan media kustom

import '../models/media_item_model.dart';

class MediaRepository {
  const MediaRepository();

  /// Daftar audio awal: aset lokal sebagai media utama offline-first
  List<MediaItemModel> getInitialAudioList() {
    return const [
      MediaItemModel(
        id: 'audio-local-1',
        title: 'Well Well Well — Family Guy',
        subtitle: 'Klip audio lokal (MP3) siap putar secara offline',
        artistOrChannel: 'Aset Lokal • MP3',
        type: MediaType.audio,
        sourceType: MediaSourceType.asset,
        sourcePath: 'assets/well-well-well-family-guy.mp3',
        category: 'Sound Clip',
      ),
    ];
  }

  /// Daftar video awal: aset lokal sebagai media utama offline-first
  List<MediaItemModel> getInitialVideoList() {
    return const [
      MediaItemModel(
        id: 'video-local-1',
        title: 'Boxing Cat',
        subtitle: 'Klip video lokal (MP4) siap putar secara offline',
        artistOrChannel: 'Aset Lokal • MP4',
        type: MediaType.video,
        sourceType: MediaSourceType.asset,
        sourcePath: 'assets/boxing-cat.mp4',
        category: 'Short Clip',
      ),
    ];
  }
}
