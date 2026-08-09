
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';

class DenomChip extends StatelessWidget {
  final String denomination;
  final AppLocalizations l10n;
  const DenomChip({super.key, required this.denomination, required this.l10n});

  Color get _color {
    switch (denomination) {
      case 'orthodox':    return AppColors.orthodoxColor;
      case 'catholic':    return AppColors.catholicColor;
      case 'evangelical': return AppColors.evangColor;
      default:            return AppColors.orthodoxColor;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _color.withOpacity(0.4)),
        ),
        child: Text(
          l10n.denominationLabel(denomination),
          style: TextStyle(
              color: _color,
              fontWeight: FontWeight.bold,
              fontSize: 12),
        ),
      );
}