
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';
import 'package:kanisati/features/church_details/presentation/widgets/info_cell.dart';
import 'package:kanisati/features/home/data/models/church_model.dart';

class QuickInfo extends StatelessWidget {
  final ChurchModel church;
  final AppLocalizations l10n;
  final Color primary;

  const QuickInfo(
      {super.key, required this.church, required this.l10n, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Row(children: [
        InfoCell(
            icon: Icons.location_on_rounded,
            label: l10n.areaLabel,
            value: church.area(
                Localizations.localeOf(context).languageCode == 'ar'),
            color: primary),
        const Divider(),
        InfoCell(
            icon: Icons.star_rounded,
            label: l10n.ratingLabel,
            value: church.rating.toStringAsFixed(1),
            color: AppColors.primaryGold),
        if (church.distanceKm != null) ...[
          const Divider(),
          InfoCell(
            icon: Icons.near_me_rounded,
            label: l10n.distanceLabel,
            value: church.distanceKm! < 1
                ? '${(church.distanceKm! * 1000).toInt()} m'
                : '${church.distanceKm!.toStringAsFixed(1)} km',
            color: AppColors.lightBlue,
          ),
        ],
      ]),
    );
  }
}

