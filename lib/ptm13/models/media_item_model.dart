// File: lib/ptm13/models/media_item_model.dart
// Model data immutable untuk item Audio & Video pada modul Pertemuan 13

enum MediaType {
  audio,
  video,
}

enum MediaSourceType {
  asset,
  network,
}

class MediaItemModel {
  final String id;
  final String title;
  final String subtitle;
  final String artistOrChannel;
  final MediaType type;
  final MediaSourceType sourceType;
  final String sourcePath;
  final String category;

  const MediaItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.artistOrChannel,
    required this.type,
    required this.sourceType,
    required this.sourcePath,
    required this.category,
  });

  bool get isLocalAsset => sourceType == MediaSourceType.asset;
  bool get isNetwork => sourceType == MediaSourceType.network;

  String get sourceBadgeLabel => isLocalAsset ? 'Aset Lokal' : 'Streaming';

  MediaItemModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? artistOrChannel,
    MediaType? type,
    MediaSourceType? sourceType,
    String? sourcePath,
    String? category,
  }) {
    return MediaItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      artistOrChannel: artistOrChannel ?? this.artistOrChannel,
      type: type ?? this.type,
      sourceType: sourceType ?? this.sourceType,
      sourcePath: sourcePath ?? this.sourcePath,
      category: category ?? this.category,
    );
  }
}
