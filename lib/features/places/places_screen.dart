import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../data/models/place.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

class PlacesScreen extends ConsumerWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () => context.pop(),
          ),
        ),
        title: Text(l10n.placesTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleIconButton(
              icon: Icons.add_rounded,
              backgroundColor: AppColors.ink,
              iconColor: Colors.white,
              onPressed: () => _openEditor(context, ref, l10n),
            ),
          ),
        ],
      ),
      body: placesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: OutlinedButton(
            onPressed: () => ref.invalidate(placesProvider),
            child: Text(l10n.retry),
          ),
        ),
        data: (places) {
          if (places.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 56, color: AppColors.muted),
                    const SizedBox(height: 12),
                    Text(l10n.emptyPlacesTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(l10n.emptyPlacesSubtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _openEditor(context, ref, l10n),
                      icon: const Icon(Icons.add_location_alt_rounded),
                      label: Text(l10n.newPlace),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: places.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) {
              final p = places[idx];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.place_rounded, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                          Text(
                            l10n.radiusLabel(p.radiusM),
                            style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openEditor(ctx, ref, l10n, existing: p),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                      onPressed: () => _deletePlace(ctx, ref, p, l10n),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deletePlace(
    BuildContext context,
    WidgetRef ref,
    SavedPlace place,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deletePlaceConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(proofRepositoryProvider).deletePlace(place.id);
      ref.invalidate(placesProvider);
    } on PostgrestException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errPlaceInUse)),
        );
      }
    }
  }

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    SavedPlace? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var pin = existing != null
        ? LatLng(existing.lat, existing.lng)
        : const LatLng(13.7563, 100.5018); // Bangkok default
    var radius = existing?.radiusM ?? 150;
    var busy = false;
    final mapCtrl = MapController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? l10n.newPlace : l10n.editPlace,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: l10n.placeNameLabel,
                  hintText: l10n.placeNameHint,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 220,
                  child: FlutterMap(
                    mapController: mapCtrl,
                    options: MapOptions(
                      initialCenter: pin,
                      initialZoom: 15,
                      onTap: (_, latLng) => setModalState(() => pin = latLng),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.proofapp.proof',
                      ),
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: pin,
                            radius: radius.toDouble(),
                            useRadiusInMeter: true,
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderColor: AppColors.primary,
                            borderStrokeWidth: 2,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: pin,
                            width: 36,
                            height: 36,
                            child: const Icon(Icons.location_pin, color: AppColors.action, size: 36),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.tapMapHint, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        var perm = await Geolocator.checkPermission();
                        if (perm == LocationPermission.denied) {
                          perm = await Geolocator.requestPermission();
                        }
                        final pos = await Geolocator.getCurrentPosition();
                        final target = LatLng(pos.latitude, pos.longitude);
                        setModalState(() => pin = target);
                        mapCtrl.move(target, 16);
                      } catch (_) {
                        // ignore
                      }
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(l10n.useMyLocation),
                  ),
                ],
              ),
              Text(l10n.radiusLabel(radius), style: const TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: radius.toDouble(),
                min: 50,
                max: 1000,
                divisions: 19,
                activeColor: AppColors.primary,
                onChanged: (v) => setModalState(() => radius = v.round()),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        final name = nameCtrl.text.trim();
                        if (name.isEmpty) return;
                        setModalState(() => busy = true);
                        await ref.read(proofRepositoryProvider).savePlace(
                              id: existing?.id,
                              name: name,
                              lat: pin.latitude,
                              lng: pin.longitude,
                              radiusM: radius,
                            );
                        ref.invalidate(placesProvider);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: Text(busy ? l10n.saving : l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
  }
}
