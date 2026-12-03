import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/audio_player_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/map_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/video_player_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/views/maps_page.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/views/media_player_page.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/views/ptm13_selector_page.dart';

import 'ptm13_map_viewmodel_test.dart';
import 'ptm13_media_viewmodel_test.dart';

/// TileProvider dummy 1x1 PNG transparan agar widget test FlutterMap berjalan offline tanpa HTTP
class _TestOfflineTileProvider extends TileProvider {
  static final Uint8List _transparentPng = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ]);

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

void main() {
  group('PTM 13 Selector, MediaPlayerPage, and MapsPage Widget Tests', () {
    late FakeAudioPlayerBackend audioBackend;
    late FakeVideoPlayerBackend videoBackend;
    late FakeMapLocationService mapService;
    late AudioPlayerViewModel audioViewModel;
    late VideoPlayerViewModel videoViewModel;
    late MapViewModel mapViewModel;

    setUp(() {
      audioBackend = FakeAudioPlayerBackend();
      videoBackend = FakeVideoPlayerBackend();
      mapService = FakeMapLocationService();

      audioViewModel = AudioPlayerViewModel(
        backend: audioBackend,
        onWillPlay: () {
          if (videoViewModel.isPlaying) {
            videoViewModel.pause();
          }
        },
      );
      videoViewModel = VideoPlayerViewModel(
        backend: videoBackend,
        onWillPlay: () {
          if (audioViewModel.isPlaying) {
            audioViewModel.pause();
          }
        },
      );
      mapViewModel = MapViewModel(locationService: mapService);
    });

    tearDown(() {
      audioViewModel.dispose();
      videoViewModel.dispose();
      mapViewModel.dispose();
    });

    Widget buildSelectorApp() {
      return MaterialApp(
        home: Ptm13SelectorPage(
          audioViewModel: audioViewModel,
          videoViewModel: videoViewModel,
          mapViewModel: mapViewModel,
          mapTileProvider: _TestOfflineTileProvider(),
        ),
      );
    }

    testWidgets('Ptm13SelectorPage lets user choose Audio, Video, or Open-Source Maps',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildSelectorApp());
      await tester.pumpAndSettle();

      expect(find.text('Pertemuan 13'), findsOneWidget);
      expect(find.text('Media Player (Audio & Video)'), findsOneWidget);
      expect(find.text('Buka Audio'), findsOneWidget);
      expect(find.text('Buka Video'), findsOneWidget);
      expect(find.text('Open-Source Maps'), findsOneWidget);

      // 1. Buka Video langsung dari halaman pemilih
      await tester.tap(find.text('Buka Video'));
      await tester.pumpAndSettle();

      expect(find.byType(MediaPlayerPage), findsOneWidget);
      expect(find.text('Boxing Cat'), findsWidgets);

      // Kembali ke halaman pemilih
      await tester.pageBack();
      await tester.pumpAndSettle();

      // 2. Scroll agar terlihat lalu buka Open-Source Maps
      await tester.ensureVisible(find.text('Buka Open-Source Maps'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buka Open-Source Maps'));
      await tester.pumpAndSettle();

      expect(find.byType(MapsPage), findsOneWidget);
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.text('UNPAM Kampus Viktor'), findsWidgets);
    });

    testWidgets('MediaPlayerPage switches Audio/Video tabs with auto-pause',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaPlayerPage(
            audioViewModel: audioViewModel,
            videoViewModel: videoViewModel,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Well Well Well — Family Guy'), findsWidgets);

      // Start playing audio
      await audioViewModel.play();
      await tester.pumpAndSettle();
      expect(audioViewModel.isPlaying, isTrue);

      // Switch to Video Player tab -> audio should auto-pause
      await tester.tap(find.text('Video Player'));
      await tester.pumpAndSettle();

      expect(audioBackend.pauseCalls, greaterThanOrEqualTo(1));
      expect(audioViewModel.isPlaying, isFalse);
      expect(find.text('Boxing Cat'), findsWidgets);
    });

    testWidgets('AddMediaBottomSheet validates form and adds custom streaming audio',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaPlayerPage(
            audioViewModel: audioViewModel,
            videoViewModel: videoViewModel,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Tambah URL Media'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Media Streaming'), findsOneWidget);

      await tester.tap(find.text('Tambah ke Playlist Audio'));
      await tester.pumpAndSettle();

      expect(find.text('Judul media wajib diisi'), findsOneWidget);
      expect(find.text('URL media wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Media'),
        'Podcast Flutter',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'URL Media (HTTPS)'),
        'https://example.com/podcast.mp3',
      );

      await tester.tap(find.text('Tambah ke Playlist Audio'));
      await tester.pumpAndSettle();

      expect(audioViewModel.playlist.length, 2);
      await tester.scrollUntilVisible(
        find.text('Podcast Flutter'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Podcast Flutter'), findsOneWidget);
    });

    testWidgets('MapsPage supports tile style switching and adding custom pin marker',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MapsPage(
            mapViewModel: mapViewModel,
            tileProvider: _TestOfflineTileProvider(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clean'));
      await tester.pumpAndSettle();
      expect(mapViewModel.tileStyle.name, 'cartoVoyager');

      await tester.tap(find.byTooltip('Tambah Pin Lokasi'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Pin Lokasi'), findsOneWidget);

      await tester.tap(find.text('Simpan Pin ke Peta'));
      await tester.pumpAndSettle();
      expect(find.text('Nama lokasi wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lokasi'),
        'Kantin Kampus Viktor',
      );
      await tester.tap(find.text('Simpan Pin ke Peta'));
      await tester.pumpAndSettle();

      expect(mapViewModel.locations.length, 5);
      expect(mapViewModel.selectedLocation.name, 'Kantin Kampus Viktor');
      expect(find.text('Kantin Kampus Viktor'), findsWidgets);
    });
  });
}
