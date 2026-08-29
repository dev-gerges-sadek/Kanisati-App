import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanisati/features/home/presentation/widgets/banner.dart';
import 'package:kanisati/features/home/presentation/widgets/church_card.dart';
import 'package:kanisati/features/home/presentation/widgets/filter_bar.dart';
import 'package:kanisati/features/home/presentation/widgets/login_shimmer.dart';
import 'package:kanisati/features/home/presentation/widgets/church_search_bar.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../map/presentation/screens/map_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../church_details/presentation/screens/church_details_screen.dart';
import '../../../ai_chat/presentation/screens/ai_chat_screen.dart';
import '../../data/repositories/church_repository.dart';
import '../bloc/home_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(ChurchRepository())..add(LoadChurchesEvent()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n     = AppLocalizations.of(context);
    final isArabic = context.watch<SettingsBloc>().state.isArabic;
    final theme    = Theme.of(context);
    final primary  = theme.colorScheme.primary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [

            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.greeting(),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textGrey)),
                      Text(l10n.appName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primary,
                            fontFamily: 'Amiri',
                          )),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.smart_toy_outlined, color: primary),
                  tooltip: l10n.aiChatTitle,
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const AiChatScreen())),
                ),
                IconButton(
                  icon: Icon(Icons.settings_outlined, color: primary),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const SettingsScreen())),
                ),
              ]),
            ),

            const SizedBox(height: 10),

            // ── Search Bar ────────────────────────────────────────────────
            ChurchSearchBar(
              hintText: l10n.searchHint,
              onChanged: (q) =>
                  context.read<HomeBloc>().add(SearchChurchesEvent(q)),
            ),

            const SizedBox(height: 8),

            // ── Filter Bar ────────────────────────────────────────────────
            BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                if (state is! HomeLoaded) return const SizedBox.shrink();
                return FilterBar(
                  current: state.currentFilter,
                  l10n: l10n,
                  primary: primary,
                  onChanged: (f) =>
                      context.read<HomeBloc>().add(FilterChurchesEvent(f)),
                );
              },
            ),

            const SizedBox(height: 8),

            // ── Body ──────────────────────────────────────────────────────
            Expanded(
              child: BlocBuilder<HomeBloc, HomeState>(
                builder: (context, state) {
                  if (state is HomeLoading) return const LoadingList();
                  if (state is HomeError) {
                    return _ErrorWidget(
                    message: state.message,
                    retryLabel: l10n.retry,
                    onRetry: () =>
                        context.read<HomeBloc>().add(LoadChurchesEvent()),
                  );
                  }
                  if (state is HomeLoaded) {
                    if (state.churches.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.church_outlined,
                                size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 12),
                            Text(
                                state.searchQuery.isNotEmpty
                                    ? l10n.errorNoResults
                                    : l10n.errorNoChurches,
                                style: TextStyle(
                                    color: Colors.grey.shade500)),
                          ],
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => context
                          .read<HomeBloc>()
                          .add(LoadChurchesEvent()),
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 100),
                        children: [
                          if (state.featured != null &&
                              state.currentFilter == 'all' &&
                              state.searchQuery.isEmpty)
                            FeaturedBanner(
                              church: state.featured!,
                              isArabic: isArabic,
                              l10n: l10n,
                              primary: primary,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChurchDetailsScreen(
                                      church: state.featured!),
                                ),
                              ),
                            ),
                          ...state.churches.map((c) => ChurchCard(
                                church: c,
                                isArabic: isArabic,
                                l10n: l10n,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChurchDetailsScreen(church: c),
                                  ),
                                ),
                              )),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),

      // ── Map FAB ────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MapScreen())),
        backgroundColor: Theme.of(context).colorScheme.primary,
        icon: const Icon(Icons.map_outlined, color: Colors.white),
        label: Text(
          AppLocalizations.of(context).mapTitle,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


class _ErrorWidget extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorWidget({ 
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 52, color: AppColors.errorRed),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 16),
            ElevatedButton(
                onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      );
}
