import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:kanisati/features/church_details/presentation/screens/church_details_screen.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../home/data/models/church_model.dart';
import '../../../home/data/repositories/church_repository.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/map_cubit.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MapCubit(ChurchRepository())..loadMap(),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatelessWidget {
  const _MapView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = context.watch<SettingsCubit>().state.isArabic;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          if (state is MapLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MapError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<MapCubit>().loadMap(),
            );
          }
          if (state is MapLoaded) {
            return Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: state.userPosition,
                    initialZoom: 12,
                    onTap: (_, __) => context.read<MapCubit>().selectChurch(null),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.kanisati.app',
                    ),
                    MarkerLayer(
                      markers: [
                        // User location marker
                        if (state.hasRealLocation)
                          Marker(
                            point: state.userPosition,
                            width: 40,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                      // ignore: deprecated_member_use
                                      color: Colors.blue.withOpacity(0.4),
                                      blurRadius: 8)
                                ],
                              ),
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        // Church markers
                        ...state.churches.map((church) => Marker(
                              point: LatLng(church.latitude, church.longitude),
                              width: 44,
                              height: 44,
                              child: GestureDetector(
                                onTap: () => context
                                    .read<MapCubit>()
                                    .selectChurch(church),
                                child: _ChurchMarker(
                                  church: church,
                                  isSelected:
                                      state.selectedChurch?.id == church.id,
                                ),
                              ),
                            )),
                      ],
                    ),
                  ],
                ),
                // Bottom sheet for selected church
                if (state.selectedChurch != null)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _ChurchBottomSheet(
                      church: state.selectedChurch!,
                      isArabic: isArabic,
                      l10n: l10n,
                      onViewDetails: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChurchDetailsScreen(
                                church: state.selectedChurch!),
                          ),
                        );
                      },
                    ),
                  ),
                // Legend
                Positioned(
                  top: 16,
                  right: 16,
                  child: _MapLegend(isArabic: isArabic),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ChurchMarker extends StatelessWidget {
  final ChurchModel church;
  final bool isSelected;

  const _ChurchMarker({required this.church, required this.isSelected});

  Color get markerColor {
    switch (church.denomination) {
      case 'orthodox':
        return AppColors.orthodoxColor;
      case 'catholic':
        return AppColors.catholicColor;
      case 'evangelical':
        return AppColors.evangelicalColor;
      default:
        return AppColors.primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isSelected ? 44 : 36,
      height: isSelected ? 44 : 36,
      decoration: BoxDecoration(
        color: markerColor,
        shape: BoxShape.circle,
        border: Border.all(
            color: isSelected ? AppColors.primaryGold : Colors.white,
            width: isSelected ? 3 : 2),
        boxShadow: [
          BoxShadow(
            color: markerColor.withOpacity(0.5),
            blurRadius: isSelected ? 12 : 6,
          )
        ],
      ),
      child: Icon(
        church.isHistoric ? Icons.account_balance : Icons.church,
        color: Colors.white,
        size: isSelected ? 22 : 18,
      ),
    );
  }
}

class _ChurchBottomSheet extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onViewDetails;

  const _ChurchBottomSheet({
    required this.church,
    required this.isArabic,
    required this.l10n,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.church, color: AppColors.primaryBlue, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  church.name(isArabic),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  church.area(isArabic),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.textGrey),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: onViewDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(l10n.directions,
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () async {
                  final url = Uri.parse(
                      'https://maps.google.com/?q=${church.latitude},${church.longitude}');
                  if (await canLaunchUrl(url)) launchUrl(url);
                },
                child: Text(l10n.directions,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.lightBlue)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  final bool isArabic;
  const _MapLegend({required this.isArabic});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LegendItem(
              color: AppColors.orthodoxColor,
              label: isArabic ? 'أرثوذكسية' : 'Orthodox'),
          const SizedBox(height: 4),
          _LegendItem(
              color: AppColors.catholicColor,
              label: isArabic ? 'كاثوليكية' : 'Catholic'),
          const SizedBox(height: 4),
          _LegendItem(
              color: AppColors.evangelicalColor,
              label: isArabic ? 'إنجيلية' : 'Evangelical'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
