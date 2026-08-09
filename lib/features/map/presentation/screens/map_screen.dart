import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../home/data/models/church_model.dart';
import '../../../home/data/repositories/church_repository.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../church_details/presentation/screens/church_details_screen.dart';
import '../bloc/map_bloc.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapBloc(ChurchRepository())..add(LoadMapEvent()),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatefulWidget {
  const _MapView();
  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  final MapController _mapCtrl = MapController();

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n    = AppLocalizations.of(context);
    final isArabic = context.watch<SettingsBloc>().state.isArabic;
    final theme   = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {

          // ── Loading ──────────────────────────────────────────────────────
          if (state is MapLoading) {
            return Center(child: CircularProgressIndicator(color: primary));
          }

          // ── Error ────────────────────────────────────────────────────────
          if (state is MapError) {
            return Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.error_outline, size: 48, color: AppColors.errorRed),
                const SizedBox(height: 12),
                Text(state.message, textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textGrey)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<MapBloc>().add(LoadMapEvent()),
                  child: Text(l10n.retry),
                ),
              ]),
            );
          }

          // ── Loaded ───────────────────────────────────────────────────────
          if (state is MapLoaded) {
            return Stack(children: [

              // ── Map ──────────────────────────────────────────────────────
              FlutterMap(
                mapController: _mapCtrl,
                options: MapOptions(
                  initialCenter: const LatLng(30.0444, 31.2357), // Cairo centre
                  initialZoom: 11.5,
                  minZoom: 8,
                  maxZoom: 18,
                  onTap: (_, __) =>
                      context.read<MapBloc>().add(ClearSelectionEvent()),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.kanisati.app',
                    maxZoom: 19,
                  ),
                  MarkerLayer(
                    markers: _buildMarkers(context, state, isArabic, l10n),
                  ),
                ],
              ),

              // ── Legend (top-right) ────────────────────────────────────────
              Positioned(
                top: 12, right: 12,
                child: _Legend(l10n: l10n),
              ),

              // ── Hint banner (shown when nothing selected) ─────────────────
              if (state.selected == null)
                Positioned(
                  bottom: 20, left: 20, right: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.touch_app, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(l10n.tapMarkerHint,
                          style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ]),
                  ),
                ),

              // ── My-location FAB ───────────────────────────────────────────
              if (state.hasRealLocation)
                Positioned(
                  bottom: state.selected != null ? 220 : 70,
                  right: 12,
                  child: FloatingActionButton.small(
                    heroTag: 'locate',
                    backgroundColor: primary,
                    tooltip: l10n.myLocation,
                    onPressed: () =>
                        _mapCtrl.move(state.userPosition, 15),
                    child: const Icon(Icons.my_location_rounded,
                        color: Colors.white),
                  ),
                ),

              // ── Church Bottom Sheet ───────────────────────────────────────
              if (state.selected != null)
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: _ChurchSheet(
                    church: state.selected!,
                    isArabic: isArabic,
                    l10n: l10n,
                    onDetails: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) =>
                          ChurchDetailsScreen(church: state.selected!)),
                    ),
                    onDirections: () => _launch(
                      'https://maps.google.com/?q='
                      '${state.selected!.latitude},'
                      '${state.selected!.longitude}',
                    ),
                  ),
                ),
            ]);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ── Build markers ──────────────────────────────────────────────────────────
  List<Marker> _buildMarkers(
    BuildContext context,
    MapLoaded state,
    bool isArabic,
    AppLocalizations l10n,
  ) {
    final markers = <Marker>[];

    // User location marker
    if (state.hasRealLocation) {
      markers.add(Marker(
        point: state.userPosition,
        width: 44, height: 44,
        child: Tooltip(
          message: l10n.myLocation,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 10)
              ],
            ),
            child: const Icon(Icons.person_rounded,
                color: Colors.white, size: 22),
          ),
        ),
      ));
    }

    // Church markers
    for (final church in state.churches) {
      final isSelected = state.selected?.id == church.id;
      final color      = _denomColor(church.denomination);

      markers.add(Marker(
        point: LatLng(church.latitude, church.longitude),
        width:  isSelected ? 52 : 40,
        height: isSelected ? 52 : 40,
        child: GestureDetector(
          onTap: () {
            // 1. Update state (highlight marker)
            context.read<MapBloc>().add(SelectChurchEvent(church));
            // 2. Zoom map to the church location
            _mapCtrl.move(
              LatLng(church.latitude, church.longitude),
              15.5,
            );
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.primaryGold : Colors.white,
                width: isSelected ? 3.5 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(isSelected ? 0.6 : 0.35),
                  blurRadius: isSelected ? 16 : 6,
                  spreadRadius: isSelected ? 2 : 0,
                ),
              ],
            ),
            child: Icon(
              church.isHistoric
                  ? Icons.account_balance_rounded
                  : Icons.church_rounded,
              color: Colors.white,
              size: isSelected ? 26 : 20,
            ),
          ),
        ),
      ));
    }

    return markers;
  }

  Color _denomColor(String d) {
    switch (d) {
      case 'orthodox':    return AppColors.orthodoxColor;
      case 'catholic':    return AppColors.catholicColor;
      case 'evangelical': return AppColors.evangColor;
      default:            return AppColors.orthodoxColor;
    }
  }
}

// ── Legend ─────────────────────────────────────────────────────────────────
class _Legend extends StatelessWidget {
  final AppLocalizations l10n;
  const _Legend({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Item(color: AppColors.orthodoxColor, label: l10n.orthodox),
          const SizedBox(height: 5),
          _Item(color: AppColors.catholicColor,  label: l10n.catholic),
          const SizedBox(height: 5),
          _Item(color: AppColors.evangColor,     label: l10n.evangelical),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final Color color;
  final String label;
  const _Item({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 7),
      Text(label, style: const TextStyle(fontSize: 12)),
    ],
  );
}

// ── Church Bottom Sheet ────────────────────────────────────────────────────
class _ChurchSheet extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onDetails;
  final VoidCallback onDirections;

  const _ChurchSheet({
    required this.church,
    required this.isArabic,
    required this.l10n,
    required this.onDetails,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme   = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: Row(children: [
        // Icon
        Container(
          width: 54, height: 54,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.church_rounded, color: primary, size: 28),
        ),
        const SizedBox(width: 12),

        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                church.name(isArabic),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                church.area(isArabic),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.textGrey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Row(children: [
                // Denomination chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _denomColor(church.denomination).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                        color: _denomColor(church.denomination).withOpacity(0.35)),
                  ),
                  child: Text(
                    l10n.denominationLabel(church.denomination),
                    style: TextStyle(
                        fontSize: 10,
                        color: _denomColor(church.denomination),
                        fontWeight: FontWeight.bold),
                  ),
                ),
                if (church.distanceKm != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.near_me, size: 11, color: AppColors.lightBlue),
                  const SizedBox(width: 2),
                  Text(
                    church.distanceKm! < 1
                        ? '${(church.distanceKm! * 1000).toInt()} m'
                        : '${church.distanceKm!.toStringAsFixed(1)} km',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.lightBlue,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ]),
            ],
          ),
        ),

        const SizedBox(width: 8),

        // Buttons
        Column(mainAxisSize: MainAxisSize.min, children: [
          ElevatedButton(
            onPressed: onDetails,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(l10n.details,
                style: const TextStyle(color: Colors.white, fontSize: 12)),
          ),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: onDirections,
            child: Text(
              l10n.directions,
              style: const TextStyle(
                color: AppColors.lightBlue,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ]),
      ]),
    );
  }

  Color _denomColor(String d) {
    switch (d) {
      case 'orthodox':    return AppColors.orthodoxColor;
      case 'catholic':    return AppColors.catholicColor;
      case 'evangelical': return AppColors.evangColor;
      default:            return AppColors.orthodoxColor;
    }
  }
}
