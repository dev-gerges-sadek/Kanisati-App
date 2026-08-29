import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';
import 'package:kanisati/core/widgets/church_image.dart';
import 'package:kanisati/features/home/data/models/church_model.dart';

class ChurchCard extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const ChurchCard({super.key, 
    required this.church,
    required this.isArabic,
    required this.l10n,
    required this.onTap,
  });

  Color get _dc {
    switch (church.denomination) {
      case 'orthodox':    return AppColors.orthodoxColor;
      case 'catholic':    return AppColors.catholicColor;
      case 'evangelical': return AppColors.evangColor;
      default:            return AppColors.orthodoxColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(children: [
          
          ClipRRect(
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(16)),
            child: SizedBox(
              width: 90,
              height: 90,
              child: ChurchImage(
                church: church,
                variant: ChurchImageVariant.thumbnail,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(church.name(isArabic),
                          style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (church.isHistoric)
                      const Text('⛪',
                          style: TextStyle(fontSize: 13)),
                  ]),
                  const SizedBox(height: 4),
                  // Denomination chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: _dc.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                          color: _dc.withOpacity(0.3)),
                    ),
                    child: Text(
                      l10n.denominationLabel(church.denomination),
                      style: TextStyle(
                          color: _dc,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Area + rating + distance
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 12, color: AppColors.textGrey),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(church.area(isArabic),
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    const Icon(Icons.star,
                        size: 12, color: AppColors.primaryGold),
                    const SizedBox(width: 2),
                    Text(church.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primaryGold,
                            fontWeight: FontWeight.bold)),
                    if (church.distanceKm != null) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.near_me,
                          size: 12, color: AppColors.lightBlue),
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
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.textGrey),
          const SizedBox(width: 10),
        ]),
      ),
    );
  }
}