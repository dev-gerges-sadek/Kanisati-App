// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeCubit = context.watch<ThemeCubit>();
    final settingsCubit = context.watch<SettingsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        children: [
          // ── Language ──────────────────────────────────────────────────
          _SectionHeader(title: l10n.settingsLanguage),
          _SettingsCard(
            child: Row(
              children: [
                const Icon(Icons.language, color: AppColors.primaryBlue),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.settingsLanguage,
                      style: theme.textTheme.bodyLarge),
                ),
                _LangButton(
                  label: 'العربية',
                  isSelected: settingsCubit.state.isArabic,
                  onTap: () =>
                      context.read<SettingsCubit>().changeLanguage('ar'),
                ),
                const SizedBox(width: 8),
                _LangButton(
                  label: 'English',
                  isSelected: !settingsCubit.state.isArabic,
                  onTap: () =>
                      context.read<SettingsCubit>().changeLanguage('en'),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingM),

          // ── Theme ─────────────────────────────────────────────────────
          _SectionHeader(title: l10n.settingsTheme),
          _SettingsCard(
            child: Row(
              children: [
                Icon(
                  themeCubit.state.isDark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: AppColors.primaryGold,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    themeCubit.state.isDark
                        ? l10n.settingsDark
                        : l10n.settingsLight,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                Switch.adaptive(
                  value: themeCubit.state.isDark,
                  onChanged: (_) =>
                      context.read<ThemeCubit>().toggleTheme(),
                  activeColor: AppColors.primaryGold,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingM),

          // ── Color ─────────────────────────────────────────────────────
          _SectionHeader(title: l10n.settingsColor),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.palette, color: AppColors.primaryGold),
                    const SizedBox(width: 12),
                    Text(l10n.settingsColor,
                        style: theme.textTheme.bodyLarge),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    AppColors.colorOptions.length,
                    (i) => GestureDetector(
                      onTap: () =>
                          context.read<ThemeCubit>().changeColor(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.colorOptions[i]['primary'],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: themeCubit.state.colorIndex == i
                                ? AppColors.primaryGold
                                : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: themeCubit.state.colorIndex == i
                              ? [
                                  BoxShadow(
                                    color: (AppColors.colorOptions[i]
                                            ['primary'] as Color)
                                        .withOpacity(0.4),
                                    blurRadius: 8,
                                  )
                                ]
                              : [],
                        ),
                        child: themeCubit.state.colorIndex == i
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    settingsCubit.state.isArabic
                        ? AppColors.colorOptions[themeCubit.state.colorIndex]
                            ['name_ar']
                        : AppColors.colorOptions[themeCubit.state.colorIndex]
                            ['name_en'],
                    style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.paddingM),

          // ── About ─────────────────────────────────────────────────────
          _SectionHeader(title: l10n.settingsAbout),
          _SettingsCard(
            child: Column(
              children: [
                const Icon(Icons.church, size: 48, color: AppColors.primaryBlue),
                const SizedBox(height: 8),
                Text(
                  'كنيستي | Kanisati',
                  style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                      fontFamily: 'Amiri'),
                ),
                const SizedBox(height: 4),
                Text(
                  'الإصدار 1.0.0',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.textGrey),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.aboutDesc,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.textGrey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.primaryGold.withOpacity(0.3)),
                  ),
                  child: const Text(
                    '🏆 الكرازة المرقسية 2026',
                    style: TextStyle(
                        color: AppColors.darkGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          bottom: AppDimensions.paddingS, right: 4, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      child: child,
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LangButton(
      {required this.label,
      required this.isSelected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textGrey,
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
