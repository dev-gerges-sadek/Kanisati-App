

import 'package:flutter/material.dart';
import 'package:kanisati/core/localization/app_localizations.dart';
import 'package:kanisati/core/widgets/church_image.dart';
import 'package:kanisati/features/home/data/models/church_model.dart';

class HeroImage extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const HeroImage({super.key, 
    required this.church,
    required this.isArabic,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [

      // Image — tappable → Wikipedia
      GestureDetector(
        onTap: onTap,
        child: ChurchImage(
          church: church,
          variant: ChurchImageVariant.hero,
          fit: BoxFit.cover,
        ),
      ),

      // Dark gradient at bottom
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withOpacity(0.72)],
            stops: const [0.4, 1.0],
          ),
        ),
      ),

      // Wikipedia tap badge (top-right)
      Positioned(
        top: 12, right: 12,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.open_in_new, color: Colors.white, size: 13),
              const SizedBox(width: 4),
              Text(l10n.tapImageWiki,
                  style: const TextStyle(color: Colors.white, fontSize: 11)),
            ]),
          ),
        ),
      ),

      // Church name at bottom
      Positioned(
        bottom: 20, left: 16, right: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              church.name(isArabic),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              church.area(isArabic),
              style: TextStyle(
                  color: Colors.white.withOpacity(0.85), fontSize: 13),
            ),
          ],
        ),
      ),
    ]);
  }
}