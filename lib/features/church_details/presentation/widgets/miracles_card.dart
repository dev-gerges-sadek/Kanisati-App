
import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';

class MiraclesCard extends StatelessWidget {
  final String text;
  const MiraclesCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primaryGold.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.auto_awesome_rounded,
              color: AppColors.primaryGold, size: 20),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(height: 1.7),
                  textAlign: TextAlign.justify)),
        ]),
      );
}