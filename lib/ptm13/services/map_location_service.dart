// File: lib/ptm13/services/map_location_service.dart
// Abstraksi layanan GPS (geolocator) dan pencarian lokasi OpenStreetMap Nominatim

import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/map_location_model.dart';

abstract class MapLocationBackend {
  Future<LatLng> getCurrentLocation();
  Future<List<MapLocationModel>> searchPlaces(String query);
}

/// Implementasi nyata berbasis Geolocator (GPS) & OpenStreetMap Nominatim API
class OpenSourceMapLocationService implements MapLocationBackend {
  static const String userAgent = 'ac.id.unpam.si.praktikum_mp_04sife02/1.0';
  final http.Client _httpClient;

  OpenSourceMapLocationService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  @override
  Future<LatLng> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Layanan GPS tidak aktif. Silakan nyalakan GPS perangkat Anda.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Izin akses lokasi ditolak oleh pengguna.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan Aplikasi.',
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return LatLng(position.latitude, position.longitude);
  }

  @override
  Future<List<MapLocationModel>> searchPlaces(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/search',
        {
          'q': trimmed,
          'format': 'json',
          'limit': '5',
          'addressdetails': '1',
        },
      );

      final response = await _httpClient.get(
        uri,
        headers: const {
          'User-Agent': userAgent,
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw Exception(
          'Server pencarian OpenStreetMap merespons kode ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) return const [];

      final results = <MapLocationModel>[];
      for (final raw in decoded) {
        if (raw is! Map) continue;
        final lat = double.tryParse(raw['lat']?.toString() ?? '');
        final lon = double.tryParse(raw['lon']?.toString() ?? '');
        final displayName = raw['display_name']?.toString() ?? '';
        if (lat == null || lon == null || displayName.isEmpty) continue;

        final parts = displayName.split(',');
        final shortTitle = parts.first.trim();
        final placeId = raw['place_id']?.toString() ?? '${lat}_$lon';

        results.add(
          MapLocationModel(
            id: 'osm-$placeId',
            name: shortTitle.isEmpty ? displayName : shortTitle,
            description: displayName,
            category: 'Hasil Pencarian',
            latitude: lat,
            longitude: lon,
            isUserAdded: true,
          ),
        );
      }
      return results;
    } on SocketException {
      throw Exception(
        'Tidak ada koneksi internet. Pencarian OpenStreetMap membutuhkan jaringan aktif.',
      );
    }
  }
}
