// File: lib/ptm13/models/map_location_model.dart
// Model lokasi & konfigurasi gaya tile peta open-source untuk Pertemuan 13

import 'package:latlong2/latlong.dart';

enum MapTileStyle {
  osmStandard,
  cartoVoyager,
  openTopo,
}

extension MapTileStyleX on MapTileStyle {
  String get label {
    switch (this) {
      case MapTileStyle.osmStandard:
        return 'Standard';
      case MapTileStyle.cartoVoyager:
        return 'Clean';
      case MapTileStyle.openTopo:
        return 'Topografi';
    }
  }

  String get urlTemplate {
    switch (this) {
      case MapTileStyle.osmStandard:
        return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
      case MapTileStyle.cartoVoyager:
        return 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
      case MapTileStyle.openTopo:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
    }
  }

  String get attributionText {
    switch (this) {
      case MapTileStyle.osmStandard:
        return 'OpenStreetMap contributors';
      case MapTileStyle.cartoVoyager:
        return 'OpenStreetMap contributors, CARTO';
      case MapTileStyle.openTopo:
        return 'OpenStreetMap contributors, OpenTopoMap';
    }
  }

  double get maxZoom {
    switch (this) {
      case MapTileStyle.openTopo:
        return 17.0;
      case MapTileStyle.osmStandard:
      case MapTileStyle.cartoVoyager:
        return 19.0;
    }
  }
}

class MapLocationModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final bool isUserAdded;

  const MapLocationModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.isUserAdded = false,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  MapLocationModel copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? latitude,
    double? longitude,
    bool? isUserAdded,
  }) {
    return MapLocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isUserAdded: isUserAdded ?? this.isUserAdded,
    );
  }

  /// Preset lokasi awal (UNPAM & landmark Jakarta)
  static List<MapLocationModel> get initialPresets => const [
        MapLocationModel(
          id: 'preset-unpam-viktor',
          name: 'UNPAM Kampus Viktor',
          description: 'Universitas Pamulang Kampus 2 (Viktor), Serpong, Tangerang Selatan',
          category: 'Kampus',
          latitude: -6.34605,
          longitude: 106.69156,
        ),
        MapLocationModel(
          id: 'preset-unpam-pusat',
          name: 'UNPAM Kampus Pusat',
          description: 'Universitas Pamulang Kampus 1, Jl. Surya Kencana No.1, Pamulang',
          category: 'Kampus',
          latitude: -6.34443,
          longitude: 106.73704,
        ),
        MapLocationModel(
          id: 'preset-unpam-witana',
          name: 'UNPAM Kampus Witana Harja',
          description: 'Universitas Pamulang Kampus 3 (Witana Harja), Pamulang',
          category: 'Kampus',
          latitude: -6.34012,
          longitude: 106.73620,
        ),
        MapLocationModel(
          id: 'preset-monas',
          name: 'Monumen Nasional (Monas)',
          description: 'Ikon bersejarah di jantung Jakarta Pusat',
          category: 'Landmark',
          latitude: -6.17539,
          longitude: 106.82715,
        ),
      ];
}
