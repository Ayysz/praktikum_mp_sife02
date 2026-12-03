// File: lib/ptm13/views/maps_tab.dart
// View MVVM untuk Open-Source Maps berbasis flutter_map & OpenStreetMap

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/map_location_model.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/map_viewmodel.dart';
import '../widgets/add_marker_bottom_sheet.dart';
import '../widgets/media_controls_bar.dart';
import '../widgets/media_surface_card.dart';

class MapsTab extends StatefulWidget {
  final MapViewModel viewModel;
  final TileProvider? tileProvider;

  const MapsTab({
    super.key,
    required this.viewModel,
    this.tileProvider,
  });

  @override
  State<MapsTab> createState() => _MapsTabState();
}

class _MapsTabState extends State<MapsTab> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  int _lastHandledCameraVersion = 0;

  @override
  void initState() {
    super.initState();
    _lastHandledCameraVersion = widget.viewModel.cameraMoveVersion;
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void didUpdateWidget(covariant MapsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_onViewModelChanged);
      _lastHandledCameraVersion = widget.viewModel.cameraMoveVersion;
      widget.viewModel.addListener(_onViewModelChanged);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    final vm = widget.viewModel;
    if (vm.cameraMoveVersion != _lastHandledCameraVersion) {
      _lastHandledCameraVersion = vm.cameraMoveVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(vm.center, vm.zoom);
        } catch (_) {
          // Abaikan jika FlutterMap belum siap pada frame awal
        }
      });
    }
  }

  Future<void> _handleMapTap(TapPosition tapPosition, LatLng point) async {
    final vm = widget.viewModel;
    if (!vm.isTapToAddMode) return;

    final result = await showAddMarkerBottomSheet(
      context,
      initialPosition: point,
    );
    if (result == null || !mounted) return;

    vm.addCustomMarker(
      name: result.name,
      description: result.description,
      category: result.category,
      latitude: result.latitude,
      longitude: result.longitude,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Pin "${result.name}" ditambahkan ke peta.'),
        backgroundColor: MediaDesignSystem.mapAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final selected = vm.selectedLocation;
        final distanceMeters = vm.distanceToSelectedMeters;
        final origin = vm.distanceOrigin;
        final visibleLocations = vm.filteredLocations;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            MediaDesignSystem.spaceLg,
            MediaDesignSystem.spaceMd,
            MediaDesignSystem.spaceLg,
            MediaDesignSystem.spaceXxl + 8,
          ),
          children: [
            // =================================================================
            // 1. SEARCH BAR (FILTER LOKAL + OPENSTREETMAP NOMINATIM)
            // =================================================================
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: vm.updateSearchQuery,
                    onSubmitted: vm.searchOnline,
                    decoration: InputDecoration(
                      hintText: 'Cari lokasi / alamat OpenStreetMap...',
                      hintStyle: MediaDesignSystem.body.copyWith(
                        color: MediaDesignSystem.inkMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: MediaDesignSystem.mapAccent,
                      ),
                      suffixIcon: vm.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan Pencarian',
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                vm.clearSearch();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: MediaDesignSystem.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                        borderSide:
                            const BorderSide(color: MediaDesignSystem.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                        borderSide: const BorderSide(
                          color: MediaDesignSystem.mapAccent,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: MediaDesignSystem.spaceSm),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: vm.isSearching
                        ? null
                        : () => vm.searchOnline(_searchController.text),
                    style: FilledButton.styleFrom(
                      backgroundColor: MediaDesignSystem.mapAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                      ),
                    ),
                    child: vm.isSearching
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Cari',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),

            // Hasil pencarian online Nominatim
            if (vm.searchResults.isNotEmpty) ...[
              const SizedBox(height: MediaDesignSystem.spaceSm),
              MediaSurfaceCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MediaDesignSystem.spaceMd,
                        vertical: 4,
                      ),
                      child: Text(
                        'Hasil OpenStreetMap (${vm.searchResults.length})',
                        style: MediaDesignSystem.caption.copyWith(
                          color: MediaDesignSystem.mapAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: MediaDesignSystem.border),
                    ...vm.searchResults.map(
                      (place) => ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: MediaDesignSystem.mapAccent,
                          size: 20,
                        ),
                        title: Text(
                          place.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MediaDesignSystem.cardTitle.copyWith(
                            fontSize: 13.5,
                          ),
                        ),
                        subtitle: Text(
                          place.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MediaDesignSystem.caption,
                        ),
                        onTap: () {
                          _searchController.clear();
                          vm.selectSearchResult(place);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (vm.errorMessage != null) ...[
              const SizedBox(height: MediaDesignSystem.spaceSm),
              MediaErrorBanner(
                message: vm.errorMessage!,
                onRetry: vm.clearError,
              ),
            ],

            const SizedBox(height: MediaDesignSystem.spaceMd),

            // =================================================================
            // 2. VIEWPORT PETA OPEN-SOURCE (FLUTTER_MAP)
            // =================================================================
            Container(
              height: 330,
              decoration: BoxDecoration(
                color: MediaDesignSystem.surfaceSubtle,
                borderRadius: BorderRadius.circular(MediaDesignSystem.radiusLg),
                border: Border.all(
                  color: vm.isTapToAddMode
                      ? MediaDesignSystem.mapAccent
                      : MediaDesignSystem.border,
                  width: vm.isTapToAddMode ? 1.8 : 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: vm.center,
                      initialZoom: vm.zoom,
                      minZoom: MapViewModel.minZoom,
                      maxZoom: vm.tileStyle.maxZoom,
                      onTap: _handleMapTap,
                      onPositionChanged: (camera, hasGesture) {
                        if (hasGesture) {
                          vm.syncCameraFromGesture(camera.center, camera.zoom);
                        }
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: vm.tileStyle.urlTemplate,
                        userAgentPackageName:
                            'ac.id.unpam.si.praktikum_mp_04sife02',
                        maxZoom: vm.tileStyle.maxZoom,
                        tileProvider: widget.tileProvider,
                      ),
                      if (vm.showDistanceLine && origin != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: [origin, selected.latLng],
                              color: MediaDesignSystem.mapAccent
                                  .withValues(alpha: 0.8),
                              strokeWidth: 3.5,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          // Marker lokasi preset & kustom
                          ...vm.locations.map((loc) {
                            final isSelected = loc.id == selected.id;
                            return Marker(
                              point: loc.latLng,
                              width: isSelected ? 46 : 38,
                              height: isSelected ? 46 : 38,
                              alignment: Alignment.topCenter,
                              child: GestureDetector(
                                onTap: () => vm.selectLocation(loc),
                                child: Tooltip(
                                  message: loc.name,
                                  child: Icon(
                                    Icons.location_pin,
                                    size: isSelected ? 44 : 34,
                                    color: isSelected
                                        ? MediaDesignSystem.mapAccent
                                        : MediaDesignSystem.danger,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          // Indikator posisi GPS pengguna
                          if (vm.userPosition != null)
                            Marker(
                              point: vm.userPosition!,
                              width: 28,
                              height: 28,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: MediaDesignSystem.videoAccent
                                      .withValues(alpha: 0.25),
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(5),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: MediaDesignSystem.videoAccent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  // Atribusi wajib OpenStreetMap & tile open-source di kiri bawah
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: MediaDesignSystem.surface.withValues(alpha: 0.9),
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusSm),
                        border: Border.all(color: MediaDesignSystem.border),
                      ),
                      child: Text(
                        '© ${vm.tileStyle.attributionText}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: MediaDesignSystem.inkSecondary,
                        ),
                      ),
                    ),
                  ),

                  // Status Pill & Banner mode tap-to-pin di kiri atas
                  Positioned(
                    top: 10,
                    left: 10,
                    child: MediaStatusPill(
                      label: vm.isTapToAddMode
                          ? 'Ketuk peta untuk menambah pin'
                          : '${vm.statusLabel} • ${vm.tileStyle.label}',
                      accentColor: MediaDesignSystem.mapAccent,
                      backgroundColor:
                          MediaDesignSystem.surface.withValues(alpha: 0.94),
                      icon: vm.isTapToAddMode
                          ? Icons.touch_app_rounded
                          : Icons.public_rounded,
                    ),
                  ),

                  // Tombol kontrol mengambang di kanan atas (Zoom, GPS, Layer, Tap-Pin)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      children: [
                        _MapOverlayActionButton(
                          tooltip: 'Perbesar Peta',
                          icon: Icons.add_rounded,
                          onTap: vm.zoomIn,
                        ),
                        const SizedBox(height: 6),
                        _MapOverlayActionButton(
                          tooltip: 'Perkecil Peta',
                          icon: Icons.remove_rounded,
                          onTap: vm.zoomOut,
                        ),
                        const SizedBox(height: 6),
                        _MapOverlayActionButton(
                          tooltip: 'Lokasi Saya (GPS)',
                          icon: Icons.my_location_rounded,
                          isLoading: vm.isLocating,
                          isActive: vm.userPosition != null,
                          onTap: vm.locateUser,
                        ),
                        const SizedBox(height: 6),
                        _MapOverlayActionButton(
                          tooltip: 'Ganti Gaya Peta',
                          icon: Icons.layers_outlined,
                          onTap: vm.cycleTileStyle,
                        ),
                        const SizedBox(height: 6),
                        _MapOverlayActionButton(
                          tooltip: 'Mode Ketuk Peta untuk Tambah Pin',
                          icon: Icons.add_location_alt_outlined,
                          isActive: vm.isTapToAddMode,
                          onTap: vm.toggleTapToAddMode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: MediaDesignSystem.spaceMd),

            // =================================================================
            // 3. PEMILIH GAYA TILE OPEN-SOURCE & UTILITAS CEPAT
            // =================================================================
            Wrap(
              spacing: MediaDesignSystem.spaceSm,
              runSpacing: MediaDesignSystem.spaceSm,
              children: [
                ...MapTileStyle.values.map(
                  (style) => MediaUtilityChipButton(
                    label: style.label,
                    icon: Icons.map_outlined,
                    isActive: vm.tileStyle == style,
                    activeColor: MediaDesignSystem.mapAccent,
                    activeBackground: MediaDesignSystem.mapAccentSoft,
                    onTap: () => vm.setTileStyle(style),
                  ),
                ),
                MediaUtilityChipButton(
                  label: vm.showDistanceLine ? 'Garis Jarak: Aktif' : 'Garis Jarak',
                  icon: Icons.straighten_rounded,
                  isActive: vm.showDistanceLine,
                  activeColor: MediaDesignSystem.mapAccent,
                  activeBackground: MediaDesignSystem.mapAccentSoft,
                  onTap: vm.toggleDistanceLine,
                ),
              ],
            ),

            const SizedBox(height: MediaDesignSystem.spaceMd),

            // =================================================================
            // 4. KARTU DETAIL LOKASI TERPILIH
            // =================================================================
            MediaSurfaceCard(
              padding: const EdgeInsets.all(MediaDesignSystem.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MediaStatusPill(
                        label: selected.category,
                        accentColor: MediaDesignSystem.mapAccent,
                        backgroundColor: MediaDesignSystem.mapAccentSoft,
                        icon: Icons.place_rounded,
                      ),
                      if (selected.isUserAdded)
                        TextButton.icon(
                          onPressed: () => vm.removeCustomMarker(selected.id),
                          style: TextButton.styleFrom(
                            foregroundColor: MediaDesignSystem.danger,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded, size: 17),
                          label: const Text('Hapus Pin'),
                        ),
                    ],
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceSm),
                  Text(
                    selected.name,
                    style: MediaDesignSystem.displayTitle.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selected.description,
                    style: MediaDesignSystem.body,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceMd),
                  const Divider(height: 1, color: MediaDesignSystem.border),
                  const SizedBox(height: MediaDesignSystem.spaceMd),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Koordinat',
                              style: MediaDesignSystem.caption,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              selected.formattedCoordinates,
                              style: MediaDesignSystem.monoTime,
                            ),
                          ],
                        ),
                      ),
                      if (distanceMeters != null)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Jarak dari ${vm.distanceOriginLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MediaDesignSystem.caption,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                MediaDesignSystem.formatDistance(distanceMeters),
                                style: MediaDesignSystem.monoTime.copyWith(
                                  color: MediaDesignSystem.mapAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: MediaDesignSystem.spaceXl),

            // =================================================================
            // 5. DAFTAR LOKASI PRESET & PIN KUSTOM
            // =================================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Lokasi Peta',
                  style: MediaDesignSystem.sectionTitle,
                ),
                Text(
                  '${visibleLocations.length} titik',
                  style: MediaDesignSystem.caption,
                ),
              ],
            ),
            const SizedBox(height: MediaDesignSystem.spaceSm),

            ...visibleLocations.map((loc) {
              final isSelected = loc.id == selected.id;
              return Padding(
                padding:
                    const EdgeInsets.only(bottom: MediaDesignSystem.spaceSm),
                child: Material(
                  color: isSelected
                      ? MediaDesignSystem.mapAccentSoft
                      : MediaDesignSystem.surface,
                  borderRadius:
                      BorderRadius.circular(MediaDesignSystem.radiusMd),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                    onTap: () => vm.selectLocation(loc),
                    child: Container(
                      padding: const EdgeInsets.all(MediaDesignSystem.spaceMd),
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                        border: Border.all(
                          color: isSelected
                              ? MediaDesignSystem.mapAccent
                                  .withValues(alpha: 0.45)
                              : MediaDesignSystem.border,
                          width: isSelected ? 1.4 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? MediaDesignSystem.mapAccent
                                  : MediaDesignSystem.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                MediaDesignSystem.radiusSm + 2,
                              ),
                            ),
                            child: Icon(
                              loc.isUserAdded
                                  ? Icons.push_pin_rounded
                                  : Icons.school_outlined,
                              color: isSelected
                                  ? Colors.white
                                  : MediaDesignSystem.inkSecondary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: MediaDesignSystem.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: MediaDesignSystem.cardTitle.copyWith(
                                    fontSize: 14,
                                    color: isSelected
                                        ? MediaDesignSystem.mapAccent
                                        : MediaDesignSystem.inkPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  loc.formattedCoordinates,
                                  style: MediaDesignSystem.monoTime.copyWith(
                                    fontSize: 11.5,
                                    color: MediaDesignSystem.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: MediaDesignSystem.spaceSm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: MediaDesignSystem.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                MediaDesignSystem.radiusSm,
                              ),
                            ),
                            child: Text(
                              loc.category,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: MediaDesignSystem.inkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _MapOverlayActionButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final bool isLoading;

  const _MapOverlayActionButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.isActive = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive
            ? MediaDesignSystem.mapAccent
            : MediaDesignSystem.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
          onTap: isLoading ? null : onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(MediaDesignSystem.radiusSm + 2),
              border: Border.all(
                color: isActive
                    ? MediaDesignSystem.mapAccent
                    : MediaDesignSystem.border,
              ),
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isActive
                            ? Colors.white
                            : MediaDesignSystem.mapAccent,
                      ),
                    )
                  : Icon(
                      icon,
                      size: 19,
                      color: isActive
                          ? Colors.white
                          : MediaDesignSystem.inkPrimary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
