import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/models/map_location_model.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/services/map_location_service.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/theme/media_design_system.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/map_viewmodel.dart';

class FakeMapLocationService implements MapLocationBackend {
  LatLng fakeUserLocation = const LatLng(-6.34500, 106.70000);
  bool throwOnLocate = false;
  bool throwOnSearch = false;
  List<MapLocationModel> fakeSearchResults = const [
    MapLocationModel(
      id: 'osm-1001',
      name: 'Stasiun Rawa Buntu',
      description: 'Stasiun Rawa Buntu, Serpong, Tangerang Selatan',
      category: 'Hasil Pencarian',
      latitude: -6.31741,
      longitude: 106.67638,
      isUserAdded: true,
    ),
  ];

  @override
  Future<LatLng> getCurrentLocation() async {
    if (throwOnLocate) {
      throw Exception('GPS tidak aktif');
    }
    return fakeUserLocation;
  }

  @override
  Future<List<MapLocationModel>> searchPlaces(String query) async {
    if (throwOnSearch) {
      throw Exception('Tidak ada koneksi internet');
    }
    return fakeSearchResults;
  }
}

void main() {
  group('MediaDesignSystem.formatDistance', () {
    test('formats meters under 1 km and kilometers >= 1 km cleanly', () {
      expect(MediaDesignSystem.formatDistance(450), '450 m');
      expect(MediaDesignSystem.formatDistance(1250), '1.3 km');
      expect(MediaDesignSystem.formatDistance(120400), '120 km');
    });
  });

  group('MapViewModel', () {
    late FakeMapLocationService service;
    late MapViewModel viewModel;

    setUp(() {
      service = FakeMapLocationService();
      viewModel = MapViewModel(locationService: service);
    });

    tearDown(() {
      viewModel.dispose();
    });

    test('initializes with 4 presets focused on UNPAM Kampus Viktor', () {
      expect(viewModel.locations.length, 4);
      expect(viewModel.selectedLocation.name, 'UNPAM Kampus Viktor');
      expect(viewModel.tileStyle, MapTileStyle.osmStandard);
      expect(viewModel.zoom, MapViewModel.defaultZoom);
    });

    test('selecting another preset updates camera, version, and computes Haversine distance', () {
      final initialVersion = viewModel.cameraMoveVersion;
      final pusat = viewModel.locations[1]; // UNPAM Kampus Pusat

      viewModel.selectLocation(pusat);

      expect(viewModel.selectedLocation.id, pusat.id);
      expect(viewModel.center, pusat.latLng);
      expect(viewModel.cameraMoveVersion, greaterThan(initialVersion));
      expect(viewModel.distanceToSelectedMeters, isNotNull);
      expect(viewModel.distanceToSelectedMeters!, greaterThan(4000));
    });

    test('supports zoomIn, zoomOut, tile style switching, and toggles', () {
      final startZoom = viewModel.zoom;
      viewModel.zoomIn();
      expect(viewModel.zoom, startZoom + 1.0);

      viewModel.zoomOut();
      expect(viewModel.zoom, startZoom);

      viewModel.setTileStyle(MapTileStyle.cartoVoyager);
      expect(viewModel.tileStyle, MapTileStyle.cartoVoyager);

      viewModel.cycleTileStyle();
      expect(viewModel.tileStyle, MapTileStyle.openTopo);

      viewModel.toggleDistanceLine();
      expect(viewModel.showDistanceLine, isFalse);

      viewModel.toggleTapToAddMode();
      expect(viewModel.isTapToAddMode, isTrue);
    });

    test('locateUser updates userPosition on success and sets error on failure', () async {
      await viewModel.locateUser();
      expect(viewModel.userPosition, service.fakeUserLocation);
      expect(viewModel.center, service.fakeUserLocation);
      expect(viewModel.statusLabel, 'GPS Aktif');

      service.throwOnLocate = true;
      await viewModel.locateUser();
      expect(viewModel.errorMessage, contains('GPS tidak aktif'));
    });

    test('adds and removes custom marker while protecting preset locations', () {
      final added = viewModel.addCustomMarker(
        name: 'Perpustakaan UNPAM',
        description: 'Gedung A',
        category: 'Kampus',
        latitude: -6.3455,
        longitude: 106.6920,
      );

      expect(viewModel.locations.length, 5);
      expect(viewModel.selectedLocation.id, added.id);
      expect(added.isUserAdded, isTrue);

      // Preset marker cannot be deleted
      viewModel.removeCustomMarker('preset-unpam-viktor');
      expect(viewModel.locations.length, 5);

      // Custom marker can be deleted
      viewModel.removeCustomMarker(added.id);
      expect(viewModel.locations.length, 4);
      expect(viewModel.selectedLocation.id, isNot(added.id));
    });

    test('searches OpenStreetMap places and selects result into locations list', () async {
      await viewModel.searchOnline('Rawa Buntu');

      expect(viewModel.searchResults.length, 1);
      expect(viewModel.searchResults.first.name, 'Stasiun Rawa Buntu');

      viewModel.selectSearchResult(viewModel.searchResults.first);
      expect(viewModel.searchResults, isEmpty);
      expect(viewModel.selectedLocation.name, 'Stasiun Rawa Buntu');
      expect(viewModel.locations.length, 5);
    });
  });
}
