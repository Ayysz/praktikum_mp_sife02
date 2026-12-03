import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/audio_player_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/viewmodels/video_player_viewmodel.dart';
import 'package:praktikum_mp_04sife02_ammar/ptm13/views/media_player_page.dart';

import 'ptm13_media_viewmodel_test.dart';

void main() {
  group('MediaPlayerPage Widget Tests', () {
    late FakeAudioPlayerBackend audioBackend;
    late FakeVideoPlayerBackend videoBackend;
    late AudioPlayerViewModel audioViewModel;
    late VideoPlayerViewModel videoViewModel;

    setUp(() {
      audioBackend = FakeAudioPlayerBackend();
      videoBackend = FakeVideoPlayerBackend();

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
    });

    tearDown(() {
      audioViewModel.dispose();
      videoViewModel.dispose();
    });

    Widget buildTestApp() {
      return MaterialApp(
        home: MediaPlayerPage(
          audioViewModel: audioViewModel,
          videoViewModel: videoViewModel,
        ),
      );
    }

    testWidgets('renders Clean Design System header, local Audio & Video defaults',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Media Player'), findsOneWidget);
      expect(find.text('MVVM'), findsOneWidget);
      expect(find.text('Audio Player'), findsOneWidget);
      expect(find.text('Video Player'), findsOneWidget);

      // Default Audio tab displays well-well-well-family-guy.mp3
      expect(find.text('Well Well Well — Family Guy'), findsWidgets);
      expect(find.text('Daftar Putar Audio'), findsOneWidget);

      // Switch to Video tab and verify Boxing Cat asset is shown
      await tester.tap(find.text('Video Player'));
      await tester.pumpAndSettle();

      expect(find.text('Boxing Cat'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Daftar Putar Video'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Daftar Putar Video'), findsOneWidget);
    });

    testWidgets('switching tabs auto-pauses active audio player',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Start playing audio
      await audioViewModel.play();
      await tester.pumpAndSettle();
      expect(audioViewModel.isPlaying, isTrue);

      // Switch to Video tab -> audio should auto-pause
      await tester.tap(find.text('Video Player'));
      await tester.pumpAndSettle();

      expect(audioBackend.pauseCalls, greaterThanOrEqualTo(1));
      expect(audioViewModel.isPlaying, isFalse);
    });

    testWidgets('AddMediaBottomSheet validates form and adds custom streaming audio',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Open BottomSheet via AppBar action icon
      await tester.tap(find.byTooltip('Tambah URL Media'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Media Streaming'), findsOneWidget);

      // Submit empty form to trigger validation
      await tester.tap(find.text('Tambah ke Playlist Audio'));
      await tester.pumpAndSettle();

      expect(find.text('Judul media wajib diisi'), findsOneWidget);
      expect(find.text('URL media wajib diisi'), findsOneWidget);

      // Enter valid title and HTTPS URL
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
  });
}
