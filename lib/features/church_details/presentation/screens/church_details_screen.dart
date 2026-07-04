import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../home/data/models/church_model.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class ChurchDetailsScreen extends StatelessWidget {
  final ChurchModel church;

  const ChurchDetailsScreen({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsCubit>().state.isArabic;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Image
                  church.images.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: church.images.first,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _fallbackHero(theme),
                        )
                      : _fallbackHero(theme),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Church name overlay
                  Positioned(
                    bottom: 20,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (church.isHistoric)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.historicChurch,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        Text(
                          church.name(isArabic),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 8)
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          church.area(isArabic),
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick Info Row
                  _QuickInfoRow(church: church, isArabic: isArabic, l10n: l10n),
                  const SizedBox(height: AppDimensions.paddingL),

                  // Action Buttons
                  _ActionButtons(church: church, l10n: l10n),
                  const SizedBox(height: AppDimensions.paddingL),

                  // Mass Times
                  if (church.massTimes.isNotEmpty) ...[
                    _SectionTitle(title: l10n.massTime, icon: Icons.access_time),
                    const SizedBox(height: AppDimensions.paddingS),
                    _MassTimesWidget(times: church.massTimes),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],

                  // Description
                  _SectionTitle(title: l10n.history, icon: Icons.history_edu),
                  const SizedBox(height: AppDimensions.paddingS),
                  Text(
                    church.description(isArabic),
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: AppDimensions.paddingL),

                  // Miracles
                  if (church.hasMiracles) ...[
                    _SectionTitle(
                        title: l10n.miracles,
                        icon: Icons.auto_awesome,
                        color: AppColors.primaryGold),
                    const SizedBox(height: AppDimensions.paddingS),
                    _MiraclesCard(church: church, isArabic: isArabic),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],

                  // Gallery (placeholder)
                  if (church.images.length > 1) ...[
                    _SectionTitle(title: l10n.gallery, icon: Icons.photo_library),
                    const SizedBox(height: AppDimensions.paddingS),
                    _GalleryWidget(images: church.images),
                    const SizedBox(height: AppDimensions.paddingL),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackHero(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primary,
      child: const Center(
        child: Icon(Icons.church, size: 80, color: Colors.white54),
      ),
    );
  }
}

class _QuickInfoRow extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;
  final AppLocalizations l10n;

  const _QuickInfoRow(
      {required this.church, required this.isArabic, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          _InfoItem(
            icon: Icons.church,
            label: l10n.denomination,
            value: church.denomination == 'orthodox'
                ? (isArabic ? 'أرثوذكسية' : 'Orthodox')
                : church.denomination == 'catholic'
                    ? (isArabic ? 'كاثوليكية' : 'Catholic')
                    : (isArabic ? 'إنجيلية' : 'Evangelical'),
          ),
          _Divider(),
          _InfoItem(
            icon: Icons.star,
            label: isArabic ? 'التقييم' : 'Rating',
            value: church.rating.toStringAsFixed(1),
            color: AppColors.primaryGold,
          ),
          if (church.distanceKm != null) ...[
            _Divider(),
            _InfoItem(
              icon: Icons.near_me,
              label: l10n.distance,
              value: church.distanceKm! < 1
                  ? '${(church.distanceKm! * 1000).toInt()} م'
                  : '${church.distanceKm!.toStringAsFixed(1)} كم',
              color: AppColors.lightBlue,
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _InfoItem(
      {required this.icon,
      required this.label,
      required this.value,
      this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: c, size: 22),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: c, fontSize: 13)),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: AppColors.divider);
  }
}

class _ActionButtons extends StatelessWidget {
  final ChurchModel church;
  final AppLocalizations l10n;

  const _ActionButtons({required this.church, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () async {
              final url = Uri.parse(
                  'https://maps.google.com/?q=${church.latitude},${church.longitude}');
              if (await canLaunchUrl(url)) launchUrl(url);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.directions, color: Colors.white),
            label: Text(l10n.directions,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        if (church.phone.isNotEmpty)
          ElevatedButton.icon(
            onPressed: () async {
              final url = Uri.parse('tel:${church.phone}');
              if (await canLaunchUrl(url)) launchUrl(url);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successGreen,
              padding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.phone, color: Colors.white),
            label: Text(l10n.callChurch,
                style: const TextStyle(color: Colors.white)),
          ),
      ],
    );
  }
}

class _MassTimesWidget extends StatelessWidget {
  final List<String> times;
  const _MassTimesWidget({required this.times});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: times
          .map((t) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time,
                        size: 14, color: theme.colorScheme.primary),
                    const SizedBox(width: 6),
                    Text(t,
                        style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

class _MiraclesCard extends StatelessWidget {
  final ChurchModel church;
  final bool isArabic;

  const _MiraclesCard({required this.church, required this.isArabic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryGold.withOpacity(0.1),
            AppColors.primaryGold.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.primaryGold.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.primaryGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              church.miracles(isArabic),
              style: const TextStyle(height: 1.7),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryWidget extends StatelessWidget {
  final List<String> images;
  const _GalleryWidget({required this.images});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            child: CachedNetworkImage(
              imageUrl: images[i],
              width: 160,
              height: 120,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                width: 160,
                color: AppColors.primaryBlue.withOpacity(0.1),
                child: const Icon(Icons.image_outlined,
                    color: AppColors.textGrey),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? color;

  const _SectionTitle(
      {required this.title, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Icon(icon, color: c, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: c,
              ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(height: 1, color: c.withOpacity(0.2)),
        ),
      ],
    );
  }
}
