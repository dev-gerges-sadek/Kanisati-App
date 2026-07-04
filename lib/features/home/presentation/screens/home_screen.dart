import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kanisati/features/church_details/presentation/screens/church_details_screen.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../cubit/home_cubit.dart';
import '../../data/repositories/church_repository.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../map/presentation/screens/map_screen.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(ChurchRepository())..loadChurches(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = context.watch<SettingsCubit>().state.isArabic;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, l10n, isArabic, theme),
            const SizedBox(height: AppDimensions.paddingS),
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeLoaded) {
                  return FilterBar(
                    currentFilter: state.currentFilter,
                    isArabic: isArabic,
                    onFilterChanged: (f) =>
                        context.read<HomeCubit>().filterChurches(f),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: AppDimensions.paddingS),
            Expanded(child: _buildBody(context, isArabic, l10n)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const MapScreen())),
        backgroundColor: theme.colorScheme.primary,
        icon: const Icon(Icons.map_outlined, color: Colors.white),
        label: Text(l10n.mapTitle,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, bool isArabic, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM, vertical: AppDimensions.paddingS),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.greeting(),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textGrey),
                ),
                Text(
                  l10n.appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                    fontFamily: 'Amiri',
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
            icon: Icon(Icons.settings_outlined, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isArabic, AppLocalizations l10n) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
          return ListView.builder(
            itemCount: 4,
            itemBuilder: (_, __) => const ChurchCardShimmer(),
          );
        }
        if (state is HomeError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () => context.read<HomeCubit>().loadChurches(),
          );
        }
        if (state is HomeLoaded) {
          if (state.churches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.church_outlined,
                      size: 64, color: AppColors.textGrey),
                  const SizedBox(height: 16),
                  Text(l10n.errorNoChurches,
                      style: const TextStyle(color: AppColors.textGrey)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => context.read<HomeCubit>().loadChurches(),
            child: ListView(
              children: [
                // Featured Banner
                if (state.featured != null && state.currentFilter == 'all')
                  FeaturedBanner(
                    church: state.featured!,
                    isArabic: isArabic,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChurchDetailsScreen(
                            church: state.featured!),
                      ),
                    ),
                  ),
                // Church List
                ...state.churches.map((church) => ChurchCard(
                      church: church,
                      isArabic: isArabic,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChurchDetailsScreen(church: church),
                        ),
                      ),
                    )),
                const SizedBox(height: 80),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
