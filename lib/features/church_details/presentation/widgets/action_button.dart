
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';
import 'package:kanisati/features/home/data/models/church_model.dart';

class Actions extends StatelessWidget {
  final ChurchModel church;
  final AppLocalizations l10n;
  final Color primary;
  final VoidCallback onDirections;
  final VoidCallback onCall;

  const Actions({super.key, 
    required this.church,
    required this.l10n,
    required this.primary,
    required this.onDirections,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onDirections,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.directions_rounded, color: Colors.white),
            label: Text(l10n.directions,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        if (church.phone.isNotEmpty) ...[
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: onCall,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              padding:
                  const EdgeInsets.symmetric(vertical: 13, horizontal: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.phone_rounded, color: Colors.white),
            label: Text(l10n.callChurch,
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ]);
}
