import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanisati/features/settings/presentation/widgets/label.dart';
import 'package:kanisati/features/settings/presentation/widgets/lang_btn.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../bloc/settings_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state   = context.watch<SettingsBloc>().state;
    final l10n    = AppLocalizations.of(context);
    final theme   = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // ── Language ────────────────────────────────────────────────────
          GroupLabel(label: l10n.settingsLanguage),
          Card(child: Row(children: [
            Icon(Icons.language_rounded, color: primary),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.settingsLanguage,
                style: theme.textTheme.bodyLarge)),
            LangBtn(
              label: 'العربية',
              selected: state.isArabic,
              primary: primary,
              onTap: () => context
                  .read<SettingsBloc>()
                  .add(ChangeLanguageEvent('ar')),
            ),
            const SizedBox(width: 8),
            LangBtn(
              label: 'English',
              selected: !state.isArabic,
              primary: primary,
              onTap: () => context
                  .read<SettingsBloc>()
                  .add(ChangeLanguageEvent('en')),
            ),
          ])),

          const SizedBox(height: 12),

          // ── Theme ────────────────────────────────────────────────────────
          GroupLabel(label: l10n.settingsTheme),
          Card(child: Row(children: [
            Icon(
              state.isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              color: AppColors.primaryGold,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(
              state.isDark ? l10n.settingsDark : l10n.settingsLight,
              style: theme.textTheme.bodyLarge,
            )),
            Switch.adaptive(
              value: state.isDark,
              activeColor: AppColors.primaryGold,
              onChanged: (_) =>
                  context.read<SettingsBloc>().add(ToggleThemeEvent()),
            ),
          ])),

          const SizedBox(height: 12),

          // ── Color ────────────────────────────────────────────────────────
          GroupLabel(label: l10n.settingsColor),
          Card(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.palette_rounded, color: AppColors.primaryGold),
                const SizedBox(width: 12),
                Text(l10n.settingsColor, style: theme.textTheme.bodyLarge),
              ]),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  AppColors.colorOptions.length,
                  (i) {
                    final selected  = state.colorIndex == i;
                    final c = AppColors.colorOptions[i]['primary'] as Color;
                    return GestureDetector(
                      onTap: () => context
                          .read<SettingsBloc>()
                          .add(ChangeColorEvent(i)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width:  selected ? 46 : 38,
                        height: selected ? 46 : 38,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryGold
                                : Colors.transparent,
                            width: selected ? 3 : 0,
                          ),
                          boxShadow: selected
                              ? [BoxShadow(
                                  color: c.withOpacity(0.5),
                                  blurRadius: 10)]
                              : [],
                        ),
                        child: selected
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  state.isArabic
                      ? AppColors.colorOptions[state.colorIndex]['name_ar']
                      : AppColors.colorOptions[state.colorIndex]['name_en'],
                  style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
            ],
          )),

          const SizedBox(height: 12),

          // ── About ────────────────────────────────────────────────────────
          GroupLabel(label: l10n.settingsAbout),
          Card(child: Column(children: [
            const SizedBox(height: 8),
            Icon(Icons.church_rounded, size: 52, color: primary),
            const SizedBox(height: 10),
            Text('Kanisati',
                style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: primary)),
            const SizedBox(height: 4),
            Text(l10n.aboutVersion,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.textGrey)),
            const SizedBox(height: 6),
            Text(l10n.aboutTagline,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.textGrey),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
          ])),

        ],
      ),
    );
  }
}
