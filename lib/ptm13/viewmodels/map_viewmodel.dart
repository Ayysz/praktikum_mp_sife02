// File: lib/ptm13/viewmodels/map_viewmodel.dart
// ViewModel MVVM untuk Open-Source Maps menggunakan ChangeNotifier

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import '../models/map_location_model.dart';
import '../services/map_location_service.dart';

class MapViewModel extends ChangeNotifier {
  static const double minZoom = 3.0;
  static const double defaultZoom = 15.0;
  static const Distance _distanceCalculator = Distance();

  final MapLocationBackend _locationService;

  late List<MapLocationModel> _locations;
  late MapLocationModel _selectedLocation;
  LatLng? _userPosition;
  late LatLng _center;
  double _zoom = defaultZoom;
  int _cameraMoveVersion = 0;

  MapTileStyle _tileStyle = MapTileStyle.osmStandard;
  bool _showDistanceLine = true;
  bool _isTapToAddMode = false;
  bool _isLocating = false;
  bool _isSearching = false;
  String _searchQuery = '';
  List<MapLocationModel> _searchResults = const [];
  String? _errorMessage;
  bool _isDisposed = false;

  MapViewModel({
    MapLocationBackend? locationService,
    List<MapLocationModel>? initialLocations,
  }) : _locationService = locationService ?? OpenSourceMapLocationService() {
    _locations = List<MapLocationModel>.from(
      initialLocations ?? MapLocationModel.initialPresets,
    );
    _selectedLocation = _locations.first;
    _center = _selectedLocation.latLng;
  }

  // ===========================================================================
  // GETTERS
  // ===========================================================================
  List<MapLocationModel> get locations => List.unmodifiable(_locations);
  MapLocationModel get selectedLocation => _selectedLocation;
  LatLng? get userPosition => _userPosition;
  LatLng get center => _center;
  double get zoom => _zoom;
  int get cameraMoveVersion => _cameraMoveVersion;

  MapTileStyle get tileStyle => _tileStyle;
  bool get showDistanceLine => _showDistanceLine;
  bool get isTapToAddMode => _isTapToAddMode;
  bool get isLocating => _isLocating;
  bool get isSearching => _isSearching;
  String get searchQuery => _searchQuery;
  List<MapLocationModel> get searchResults => List.unmodifiable(_searchResults);
  String? get errorMessage => _errorMessage;

  /// Titik asal pengukuran jarak: GPS pengguna jika tersedia, atau Kampus Viktor sebagai acuan default
  LatLng? get distanceOrigin {
    if (_userPosition != null) return _userPosition;
    final defaultRef = _locations.isNotEmpty ? _locations.first : null;
    if (defaultRef == null || defaultRef.id == _selectedLocation.id) {
      return null;
    }
    return defaultRef.latLng;
  }

  String get distanceOriginLabel {
    if (_userPosition != null) return 'Lokasi Anda';
    return _locations.isNotEmpty ? _locations.first.name : 'Titik Awal';
  }

  /// Jarak lurus (Haversine) dalam meter dari titik asal ke lokasi terpilih
  double? get distanceToSelectedMeters {
    final origin = distanceOrigin;
    if (origin == null) return null;
    return _distanceCalculator.as(
      LengthUnit.Meter,
      origin,
      _selectedLocation.latLng,
    );
  }

  /// Daftar lokasi lokal yang terfilter oleh kata kunci pencarian (offline filter)
  List<MapLocationModel> get filteredLocations {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_locations);
    return _locations.where((loc) {
      return loc.name.toLowerCase().contains(q) ||
          loc.description.toLowerCase().contains(q) ||
          loc.category.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  String get statusLabel {
    if (_errorMessage != null) return 'Error';
    if (_isLocating) return 'Mencari GPS...';
    if (_isSearching) return 'Mencari Lokasi...';
    if (_isTapToAddMode) return 'Mode Tambah Pin';
    if (_userPosition != null) return 'GPS Aktif';
    return 'OpenStreetMap';
  }

  // ===========================================================================
  // KONTROL KAMERA & LOKASI
  // ===========================================================================
  void syncCameraFromGesture(LatLng newCenter, double newZoom) {
    _center = newCenter;
    _zoom = newZoom;
  }

  void selectLocation(MapLocationModel location, {double? targetZoom}) {
    _selectedLocation = location;
    _center = location.latLng;
    _zoom = (targetZoom ?? 16.0).clamp(minZoom, _tileStyle.maxZoom);
    _errorMessage = null;
    _cameraMoveVersion++;
    _safeNotify();
  }

  void zoomIn() {
    final nextZoom = (_zoom + 1.0).clamp(minZoom, _tileStyle.maxZoom);
    if (nextZoom == _zoom) return;
    _zoom = nextZoom;
    _cameraMoveVersion++;
    _safeNotify();
  }

  void zoomOut() {
    final nextZoom = (_zoom - 1.0).clamp(minZoom, _tileStyle.maxZoom);
    if (nextZoom == _zoom) return;
    _zoom = nextZoom;
    _cameraMoveVersion++;
    _safeNotify();
  }

  void setTileStyle(MapTileStyle style) {
    if (_tileStyle == style) return;
    _tileStyle = style;
    if (_zoom > style.maxZoom) {
      _zoom = style.maxZoom;
      _cameraMoveVersion++;
    }
    _safeNotify();
  }

  void cycleTileStyle() {
    final values = MapTileStyle.values;
    final nextIndex = (values.indexOf(_tileStyle) + 1) % values.length;
    setTileStyle(values[nextIndex]);
  }

  void toggleDistanceLine() {
    _showDistanceLine = !_showDistanceLine;
    _safeNotify();
  }

  void toggleTapToAddMode() {
    _isTapToAddMode = !_isTapToAddMode;
    _safeNotify();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  // ===========================================================================
  // GPS LOKASI PENGGUNA
  // ===========================================================================
  Future<void> locateUser() async {
    _isLocating = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final pos = await _locationService.getCurrentLocation();
      _userPosition = pos;
      _center = pos;
      _zoom = 16.0.clamp(minZoom, _tileStyle.maxZoom);
      _cameraMoveVersion++;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLocating = false;
      _safeNotify();
    }
  }

  // ===========================================================================
  // MANAJEMEN MARKER KUSTOM
  // ===========================================================================
  MapLocationModel addCustomMarker({
    required String name,
    required String description,
    required String category,
    required double latitude,
    required double longitude,
  }) {
    final marker = MapLocationModel(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Pin lokasi kustom pada peta OpenStreetMap'
          : description.trim(),
      category: category.trim().isEmpty ? 'Pin Kustom' : category.trim(),
      latitude: latitude,
      longitude: longitude,
      isUserAdded: true,
    );

    _locations = [marker, ..._locations];
    _isTapToAddMode = false;
    selectLocation(marker, targetZoom: 16.0);
    return marker;
  }

  void removeCustomMarker(String id) {
    final target = _locations.where((item) => item.id == id).firstOrNull;
    if (target == null || !target.isUserAdded) return;

    _locations = _locations.where((item) => item.id != id).toList();
    if (_selectedLocation.id == id && _locations.isNotEmpty) {
      selectLocation(_locations.first, targetZoom: defaultZoom);
    } else {
      _safeNotify();
    }
  }

  // ===========================================================================
  // PENCARIAN LOKAL & ONLINE (OPENSTREETMAP NOMINATIM)
  // ===========================================================================
  void updateSearchQuery(String query) {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _searchResults = const [];
    }
    _safeNotify();
  }

  Future<void> searchOnline([String? overrideQuery]) async {
    final query = (overrideQuery ?? _searchQuery).trim();
    _searchQuery = query;

    if (query.isEmpty) {
      _searchResults = const [];
      _errorMessage = null;
      _safeNotify();
      return;
    }

    _isSearching = true;
    _errorMessage = null;
    _safeNotify();

    try {
      final results = await _locationService.searchPlaces(query);
      _searchResults = results;
      if (results.isEmpty) {
        _errorMessage = 'Lokasi "$query" tidak ditemukan di OpenStreetMap.';
      }
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isSearching = false;
      _safeNotify();
    }
  }

  void selectSearchResult(MapLocationModel place) {
    final exists = _locations.any((item) => item.id == place.id);
    if (!exists) {
      _locations = [place, ..._locations];
    }
    _searchResults = const [];
    _searchQuery = '';
    selectLocation(place, targetZoom: 16.0);
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = const [];
    _errorMessage = null;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
