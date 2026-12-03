// File: lib/ptm13/widgets/add_marker_bottom_sheet.dart
// BottomSheet untuk menambahkan pin lokasi kustom pada peta OpenStreetMap

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../theme/media_design_system.dart';

class AddMarkerResult {
  final String name;
  final String description;
  final String category;
  final double latitude;
  final double longitude;

  const AddMarkerResult({
    required this.name,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
  });
}

Future<AddMarkerResult?> showAddMarkerBottomSheet(
  BuildContext context, {
  required LatLng initialPosition,
}) {
  return showModalBottomSheet<AddMarkerResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _AddMarkerBottomSheet(
      initialPosition: initialPosition,
    ),
  );
}

class _AddMarkerBottomSheet extends StatefulWidget {
  final LatLng initialPosition;

  const _AddMarkerBottomSheet({required this.initialPosition});

  @override
  State<_AddMarkerBottomSheet> createState() => _AddMarkerBottomSheetState();
}

class _AddMarkerBottomSheetState extends State<_AddMarkerBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  String _selectedCategory = 'Pin Kustom';

  static const List<String> _categories = [
    'Pin Kustom',
    'Kampus',
    'Kuliner',
    'Landmark',
    'Fasilitas',
  ];

  @override
  void initState() {
    super.initState();
    _latController = TextEditingController(
      text: widget.initialPosition.latitude.toStringAsFixed(6),
    );
    _lngController = TextEditingController(
      text: widget.initialPosition.longitude.toStringAsFixed(6),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final lat = double.parse(_latController.text.trim().replaceAll(',', '.'));
    final lng = double.parse(_lngController.text.trim().replaceAll(',', '.'));

    Navigator.pop(
      context,
      AddMarkerResult(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        latitude: lat,
        longitude: lng,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaDesignSystem.spaceLg,
        left: MediaDesignSystem.spaceXl,
        right: MediaDesignSystem.spaceXl,
        bottom:
            MediaQuery.of(context).viewInsets.bottom + MediaDesignSystem.spaceXxl,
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
                  margin:
                      const EdgeInsets.only(bottom: MediaDesignSystem.spaceLg),
                  decoration: BoxDecoration(
                    color: MediaDesignSystem.borderStrong,
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusPill),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MediaDesignSystem.mapAccentSoft,
                      borderRadius:
                          BorderRadius.circular(MediaDesignSystem.radiusMd),
                    ),
                    child: const Icon(
                      Icons.add_location_alt_rounded,
                      color: MediaDesignSystem.mapAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: MediaDesignSystem.spaceMd),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Pin Lokasi',
                          style: MediaDesignSystem.sectionTitle,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Simpan penanda titik baru pada OpenStreetMap',
                          style: MediaDesignSystem.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MediaDesignSystem.spaceLg),

              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Nama Lokasi',
                  hintText: 'Contoh: Perpustakaan UNPAM',
                  prefixIcon: const Icon(Icons.place_outlined),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama lokasi wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),

              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: const Icon(Icons.label_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Latitude',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(MediaDesignSystem.radiusMd),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Wajib diisi';
                        }
                        final parsed =
                            double.tryParse(value.trim().replaceAll(',', '.'));
                        if (parsed == null || parsed < -90 || parsed > 90) {
                          return '-90 s/d 90';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: MediaDesignSystem.spaceMd),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Longitude',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(MediaDesignSystem.radiusMd),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Wajib diisi';
                        }
                        final parsed =
                            double.tryParse(value.trim().replaceAll(',', '.'));
                        if (parsed == null || parsed < -180 || parsed > 180) {
                          return '-180 s/d 180';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),

              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Catatan / Alamat (Opsional)',
                  hintText: 'Contoh: Gedung A Lantai 3',
                  prefixIcon: const Icon(Icons.notes_rounded),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
              ),
              const SizedBox(height: MediaDesignSystem.spaceXl),

              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: MediaDesignSystem.mapAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                icon: const Icon(Icons.add_location_rounded),
                label: const Text(
                  'Simpan Pin ke Peta',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
