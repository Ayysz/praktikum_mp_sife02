// File: lib/ptm13/widgets/add_media_bottom_sheet.dart
// BottomSheet untuk menambahkan URL media Audio atau Video kustom ke playlist

import 'package:flutter/material.dart';
import '../models/media_item_model.dart';
import '../theme/media_design_system.dart';

class AddMediaResult {
  final MediaType type;
  final String title;
  final String url;
  final String creator;

  const AddMediaResult({
    required this.type,
    required this.title,
    required this.url,
    required this.creator,
  });
}

Future<AddMediaResult?> showAddMediaBottomSheet(
  BuildContext context, {
  required MediaType initialType,
}) {
  return showModalBottomSheet<AddMediaResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AddMediaBottomSheet(initialType: initialType),
  );
}

class _AddMediaBottomSheet extends StatefulWidget {
  final MediaType initialType;

  const _AddMediaBottomSheet({required this.initialType});

  @override
  State<_AddMediaBottomSheet> createState() => _AddMediaBottomSheetState();
}

class _AddMediaBottomSheetState extends State<_AddMediaBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  final _creatorController = TextEditingController();

  late MediaType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _creatorController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      AddMediaResult(
        type: _selectedType,
        title: _titleController.text.trim(),
        url: _urlController.text.trim(),
        creator: _creatorController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAudio = _selectedType == MediaType.audio;
    final accent = isAudio
        ? MediaDesignSystem.audioAccent
        : MediaDesignSystem.videoAccent;
    final accentSoft = isAudio
        ? MediaDesignSystem.audioAccentSoft
        : MediaDesignSystem.videoAccentSoft;

    return Container(
      padding: EdgeInsets.only(
        top: MediaDesignSystem.spaceLg,
        left: MediaDesignSystem.spaceXl,
        right: MediaDesignSystem.spaceXl,
        bottom: MediaQuery.of(context).viewInsets.bottom + MediaDesignSystem.spaceXxl,
      ),
      decoration: const BoxDecoration(
        color: MediaDesignSystem.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(MediaDesignSystem.radiusXl),
        ),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  margin: const EdgeInsets.only(bottom: MediaDesignSystem.spaceLg),
                  decoration: BoxDecoration(
                    color: MediaDesignSystem.borderStrong,
                    borderRadius: BorderRadius.circular(MediaDesignSystem.radiusPill),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentSoft,
                      borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                    ),
                    child: Icon(
                      isAudio ? Icons.library_music_rounded : Icons.video_library_rounded,
                      color: accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: MediaDesignSystem.spaceMd),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Media Streaming',
                          style: MediaDesignSystem.sectionTitle,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Masukkan URL MP3 atau MP4 publik (HTTPS)',
                          style: MediaDesignSystem.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MediaDesignSystem.spaceLg),

              // Pemilih tipe media (Audio / Video)
              SegmentedButton<MediaType>(
                segments: const [
                  ButtonSegment<MediaType>(
                    value: MediaType.audio,
                    icon: Icon(Icons.headphones_rounded, size: 18),
                    label: Text('Audio'),
                  ),
                  ButtonSegment<MediaType>(
                    value: MediaType.video,
                    icon: Icon(Icons.play_circle_outline_rounded, size: 18),
                    label: Text('Video'),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() => _selectedType = selection.first);
                },
              ),
              const SizedBox(height: MediaDesignSystem.spaceLg),

              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Judul Media',
                  hintText: isAudio
                      ? 'Contoh: Podcast Teknologi'
                      : 'Contoh: Demo Flutter UI',
                  prefixIcon: const Icon(Icons.title_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul media wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),

              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'URL Media (HTTPS)',
                  hintText: isAudio
                      ? 'https://example.com/audio.mp3'
                      : 'https://example.com/video.mp4',
                  prefixIcon: const Icon(Icons.link_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'URL media wajib diisi';
                  }
                  final uri = Uri.tryParse(value.trim());
                  if (uri == null ||
                      (!uri.isScheme('https') && !uri.isScheme('http')) ||
                      uri.host.isEmpty) {
                    return 'Masukkan URL valid (diawali http:// atau https://)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),

              TextFormField(
                controller: _creatorController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: isAudio ? 'Artis / Sumber (Opsional)' : 'Channel / Sumber (Opsional)',
                  hintText: 'Contoh: Arsip Praktikum',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: MediaDesignSystem.spaceXl),

              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  isAudio ? 'Tambah ke Playlist Audio' : 'Tambah ke Playlist Video',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
