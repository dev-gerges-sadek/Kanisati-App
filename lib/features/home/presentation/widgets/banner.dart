import 'package:flutter/material.dart';
import 'package:kanisati/core/constants/app_colors.dart';
import 'package:kanisati/core/localization/app_localizations.dart';
import 'package:kanisati/core/widgets/church_image.dart';
import 'package:kanisati/features/home/data/models/church_model.dart';

class FeaturedBanner extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;
  final Color primary;
  final VoidCallback onTap;

  const FeaturedBanner({super.key, 
    required this.church,
    required this.isArabic,
    required this.l10n,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 200,
        margin: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primary, primary.withOpacity(0.75)],
          ),
          boxShadow: [
            BoxShadow(
                color: primary.withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 6))
          ],
        ),
        child: Stack(children: [
          
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Opacity(
              opacity: 0.18,
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: ChurchImage(
                  church: church,
                  variant: ChurchImageVariant.hero,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Decorative icon
          Positioned(
            right: -18, top: -18,
            child: Icon(Icons.church,
                size: 110,
                color: AppColors.primaryGold.withOpacity(0.18)),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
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
                  child: Text(l10n.featuredChurch,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(church.name(isArabic),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold),
                    maxLines: 2),
                const SizedBox(height: 4),
                Text(church.area(isArabic),
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
