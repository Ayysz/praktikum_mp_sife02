// File: lib/ptm13/views/video_fullscreen_page.dart
// Mode layar penuh (landscape) untuk Video Player Pertemuan 13

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/video_player_viewmodel.dart';
import '../widgets/media_controls_bar.dart';

class VideoFullscreenPage extends StatefulWidget {
  final VideoPlayerViewModel viewModel;

  const VideoFullscreenPage({
    super.key,
    required this.viewModel,
  });

  @override
  State<VideoFullscreenPage> createState() => _VideoFullscreenPageState();
}

class _VideoFullscreenPageState extends State<VideoFullscreenPage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return Scaffold(
      backgroundColor: MediaDesignSystem.cinemaCanvas,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: vm.toggleControlsVisibility,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: AspectRatio(
                      aspectRatio: vm.aspectRatio,
                      child: vm.buildVideoSurface(),
                    ),
                  ),

                  // Overlay kontrol fullscreen
                  IgnorePointer(
                    ignoring: !vm.showControls,
                    child: AnimatedOpacity(
                      opacity: vm.showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xB3090D16),
                              Color(0x33090D16),
                              Color(0xCC090D16),
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Bar atas: judul & tombol tutup fullscreen
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: MediaDesignSystem.spaceLg,
                                vertical: MediaDesignSystem.spaceSm,
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    tooltip: 'Keluar Layar Penuh',
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      vm.currentVideo?.title ?? 'Video Player',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: vm.cyclePlaybackSpeed,
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(
                                      '${vm.playbackSpeed}x',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Kontrol tengah
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  tooltip: 'Mundur 10 detik',
                                  onPressed: vm.skipBackward,
                                  icon: const Icon(
                                    Icons.replay_10_rounded,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                ),
                                const SizedBox(width: 28),
                                Material(
                                  color: MediaDesignSystem.videoAccent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: vm.togglePlayPause,
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: Icon(
                                        vm.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 38,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 28),
                                IconButton(
                                  tooltip: 'Maju 10 detik',
                                  onPressed: vm.skipForward,
                                  icon: const Icon(
                                    Icons.forward_10_rounded,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                ),
                              ],
                            ),

                            // Bar bawah: seekbar + mute + exit fullscreen
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                MediaDesignSystem.spaceXl,
                                0,
                                MediaDesignSystem.spaceXl,
                                MediaDesignSystem.spaceMd,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: MediaTimeSlider(
                                      position: vm.position,
                                      duration: vm.duration,
                                      activeColor: MediaDesignSystem.videoAccent,
                                      darkTheme: true,
                                      onSeek: vm.seek,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: vm.isMuted ? 'Aktifkan Suara' : 'Bisukan',
                                    onPressed: vm.toggleMute,
                                    icon: Icon(
                                      vm.isMuted
                                          ? Icons.volume_off_rounded
                                          : Icons.volume_up_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Keluar Layar Penuh',
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(
                                      Icons.fullscreen_exit_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
