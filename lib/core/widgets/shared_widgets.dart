import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../../features/home/data/models/church_model.dart';
import '../localization/app_localizations.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Church Card
// ─────────────────────────────────────────────────────────────────────────────
class ChurchCard extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final VoidCallback onTap;

  const ChurchCard({
    super.key,
    required this.church,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM,
            vertical: AppDimensions.paddingS),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppDimensions.radiusL)),
              child: _buildImage(context),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          church.name(isArabic),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (church.isHistoric) _HistoricBadge(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _DenominationBadge(denomination: church.denomination, isArabic: isArabic),
                      const Spacer(),
                      if (church.distanceKm != null)
                        _DistanceChip(distanceKm: church.distanceKm!),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: AppColors.textGrey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          church.area(isArabic),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: AppColors.textGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.star, size: 14, color: AppColors.primaryGold),
                      const SizedBox(width: 2),
                      Text(
                        church.rating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryGold,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (church.images.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: church.images.first,
        height: 160,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => _shimmerBox(),
        errorWidget: (_, __, ___) => _fallbackImage(context),
      );
    }
    return _fallbackImage(context);
  }

  Widget _fallbackImage(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      color: AppColors.primaryBlue.withOpacity(0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.church, size: 48, color: AppColors.primaryBlue.withOpacity(0.5)),
          const SizedBox(height: 8),
          Text(
            church.name(true),
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox() => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(height: 160, color: Colors.white),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Featured Banner
// ─────────────────────────────────────────────────────────────────────────────
class FeaturedBanner extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final VoidCallback onTap;

  const FeaturedBanner({
    super.key,
    required this.church,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppDimensions.featuredBannerHeight,
        margin: const EdgeInsets.all(AppDimensions.paddingM),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryBlue,
              AppColors.lightBlue,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
                child: Opacity(
                  opacity: 0.15,
                  child: Image.network(
                    church.images.isNotEmpty ? church.images.first : '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),
            ),
            // Gold decorative cross
            Positioned(
              right: -20,
              top: -20,
              child: Icon(
                Icons.church,
                size: 120,
                color: AppColors.primaryGold.withOpacity(0.2),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l10n.featuredChurch,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    church.name(isArabic),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    church.area(isArabic),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Filter Bar
// ─────────────────────────────────────────────────────────────────────────────
class FilterBar extends StatelessWidget {
  final String currentFilter;
  final bool isArabic;
  final Function(String) onFilterChanged;

  const FilterBar({
    super.key,
    required this.currentFilter,
    required this.isArabic,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = [
      {'key': 'all', 'label': l10n.filterAll, 'icon': Icons.apps},
      {'key': 'orthodox', 'label': l10n.filterOrthodox, 'icon': Icons.church},
      {'key': 'catholic', 'label': l10n.filterCatholic, 'icon': Icons.church},
      {'key': 'evangelical', 'label': l10n.filterEvangelical, 'icon': Icons.church},
      {'key': 'historic', 'label': l10n.filterHistoric, 'icon': Icons.history_edu},
    ];

    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingM),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final f = filters[index];
          final isSelected = currentFilter == f['key'];
          final theme = Theme.of(context);
          return GestureDetector(
            onTap: () => onFilterChanged(f['key'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.cardColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusRound),
                border: Border.all(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : AppColors.divider,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: theme.colorScheme.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Text(
                f['label'] as String,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textGrey,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small Widgets
// ─────────────────────────────────────────────────────────────────────────────
class _HistoricBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryGold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.5)),
      ),
      child: const Text('⛪', style: TextStyle(fontSize: 12)),
    );
  }
}

class _DenominationBadge extends StatelessWidget {
  final String denomination;
  final bool isArabic;

  const _DenominationBadge(
      {required this.denomination, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (denomination) {
      case 'orthodox':
        color = AppColors.orthodoxColor;
        label = isArabic ? 'أرثوذكسية' : 'Orthodox';
        break;
      case 'catholic':
        color = AppColors.catholicColor;
        label = isArabic ? 'كاثوليكية' : 'Catholic';
        break;
      default:
        color = AppColors.evangelicalColor;
        label = isArabic ? 'إنجيلية' : 'Evangelical';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _DistanceChip extends StatelessWidget {
  final double distanceKm;
  const _DistanceChip({required this.distanceKm});

  @override
  Widget build(BuildContext context) {
    final label = distanceKm < 1
        ? '${(distanceKm * 1000).toInt()} م'
        : '${distanceKm.toStringAsFixed(1)} كم';
    return Row(
      children: [
        const Icon(Icons.near_me, size: 12, color: AppColors.lightBlue),
        const SizedBox(width: 2),
        Text(label,
            style: const TextStyle(
                color: AppColors.lightBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading Widget
// ─────────────────────────────────────────────────────────────────────────────
class ChurchCardShimmer extends StatelessWidget {
  const ChurchCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingM, vertical: AppDimensions.paddingS),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                height: 160,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppDimensions.radiusL)),
                )),
            Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 16, width: 180, color: Colors.white),
                  const SizedBox(height: 8),
                  Container(height: 12, width: 100, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error Widget
// ─────────────────────────────────────────────────────────────────────────────
class AppErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AppErrorWidget({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.errorRed),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}
