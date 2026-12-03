// File: lib/ptm13/views/maps_page.dart
// Halaman khusus Open-Source Maps (Clean Design System + MVVM) pada Pertemuan 13

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/map_viewmodel.dart';
import '../widgets/add_marker_bottom_sheet.dart';
import 'maps_tab.dart';

class MapsPage extends StatefulWidget {
  final MapViewModel? mapViewModel;
  final TileProvider? tileProvider;

  const MapsPage({
    super.key,
    this.mapViewModel,
    this.tileProvider,
  });

  @override
  State<MapsPage> createState() => _MapsPageState();
}

class _MapsPageState extends State<MapsPage> {
  late final MapViewModel _mapViewModel;
  late final bool _ownsMapViewModel;

  @override
  void initState() {
    super.initState();
    _ownsMapViewModel = widget.mapViewModel == null;
    _mapViewModel = widget.mapViewModel ?? MapViewModel();
  }

  @override
  void dispose() {
    if (_ownsMapViewModel) {
      _mapViewModel.dispose();
    }
    super.dispose();
  }

  Future<void> _handleAddCustomMarker() async {
    final result = await showAddMarkerBottomSheet(
      context,
      initialPosition: _mapViewModel.center,
    );

    if (result == null || !mounted) return;

    _mapViewModel.addCustomMarker(
      name: result.name,
      description: result.description,
      category: result.category,
      latitude: result.latitude,
      longitude: result.longitude,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pin "${result.name}" berhasil ditambahkan ke peta.'),
        backgroundColor: MediaDesignSystem.mapAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MediaDesignSystem.canvas,
      appBar: AppBar(
        backgroundColor: MediaDesignSystem.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: MediaDesignSystem.border),
        ),
        title: Row(
          children: [
            const Flexible(
              child: Text(
                'Open-Source Maps',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: MediaDesignSystem.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: MediaDesignSystem.mapAccentSoft,
                borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm),
              ),
              child: const Text(
                'MVVM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MediaDesignSystem.mapAccent,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah Pin Lokasi',
            onPressed: _handleAddCustomMarker,
            icon: const Icon(
              Icons.add_location_alt_outlined,
              color: MediaDesignSystem.inkPrimary,
            ),
          ),
        ],
      ),
      body: MapsTab(
        viewModel: _mapViewModel,
        tileProvider: widget.tileProvider,
      ),
    );
  }
}
