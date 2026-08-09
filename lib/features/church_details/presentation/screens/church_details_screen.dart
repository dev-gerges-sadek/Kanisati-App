import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanisati/features/church_details/presentation/widgets/demoniation_chip.dart';
import 'package:kanisati/features/church_details/presentation/widgets/hero_image.dart';
import 'package:kanisati/features/church_details/presentation/widgets/mass_time.dart';
import 'package:kanisati/features/church_details/presentation/widgets/miracles_card.dart';
import 'package:kanisati/features/church_details/presentation/widgets/quick_info_row.dart';
import 'package:kanisati/features/church_details/presentation/widgets/section_title.dart';
import 'package:kanisati/features/church_details/presentation/widgets/wikipedia_button.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../home/data/models/church_model.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';

class ChurchDetailsScreen extends StatelessWidget {
  final ChurchModel church;
  const ChurchDetailsScreen({super.key, required this.church});

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsBloc>().state.isArabic;
    final l10n     = AppLocalizations.of(context);
    final theme    = Theme.of(context);
    final primary  = theme.colorScheme.primary;

    return Scaffold(
      body: CustomScrollView(
        slivers: [

          // ── Hero / App Bar ───────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: HeroImage(
                church: church,
                isArabic: isArabic,
                l10n: l10n,
                // Tap image → Wikipedia
                onTap: () => _launch(church.wikipediaUrl),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Title + historic badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          church.name(isArabic),
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold, color: primary),
                        ),
                      ),
                      if (church.isHistoric) ...[
                        const SizedBox(width: 8),
                        Badge(
                          label: Text('⛪ ${l10n.historic}'),
                          backgroundColor: AppColors.primaryGold,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Denomination chip
                  DenomChip(
                      denomination: church.denomination, l10n: l10n),
                  const SizedBox(height: 16),

                  // Quick info row
                  QuickInfo(church: church, l10n: l10n, primary: primary),
                  const SizedBox(height: 16),

                  // Action buttons
                  _Actions(
                    church: church,
                    l10n: l10n,
                    primary: primary,
                    onDirections: () => _launch(
                      'https://maps.google.com/?q='
                      '${church.latitude},${church.longitude}',
                    ),
                    onCall: () => _launch('tel:${church.phone}'),
                  ),
                  const SizedBox(height: 22),

                  // Mass times
                  if (church.massTimes.isNotEmpty) ...[
                    SectionTitle(
                        title: l10n.massTime,
                        icon: Icons.access_time_rounded,
                        color: primary),
                    const SizedBox(height: 10),
                    MassTimes(times: church.massTimes, primary: primary),
                    const SizedBox(height: 22),
                  ],

                  // Description / History
                  SectionTitle(
                      title: l10n.history,
                      icon: Icons.history_edu_rounded,
                      color: primary),
                  const SizedBox(height: 10),
                  Text(
                    church.description(isArabic),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(height: 1.8, color: Colors.black87),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 22),

                  // Miracles
                  if (church.hasMiracles) ...[
                    SectionTitle(
                        title: l10n.miracles,
                        icon: Icons.auto_awesome_rounded,
                        color: AppColors.primaryGold),
                    const SizedBox(height: 10),
                    MiraclesCard(text: church.miracles(isArabic)),
                    const SizedBox(height: 22),
                  ],

                  // Wikipedia button (tap image OR this button)
                  WikiButton(
                    label: l10n.viewOnWikipedia,
                    onTap: () => _launch(church.wikipediaUrl),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Divider extends StatelessWidget {
  const Divider({super.key});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: AppColors.divider);
}

// Action buttons (Directions + Call)
class _Actions extends StatelessWidget {
  final ChurchModel church;
  final AppLocalizations l10n;
  final Color primary;
  final VoidCallback onDirections;
  final VoidCallback onCall;

  const _Actions({required this.church,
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
