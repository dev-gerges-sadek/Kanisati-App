import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_colors.dart';
part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit()
      : super(const ThemeState(
          isDark: false,
          primaryColor: AppColors.primaryBlue,
          accentColor: AppColors.primaryGold,
          colorIndex: 0,
        ));

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDark') ?? false;
    final colorIndex = prefs.getInt('colorIndex') ?? 0;
    final colorOption = AppColors.colorOptions[colorIndex];
    emit(state.copyWith(
      isDark: isDark,
      primaryColor: colorOption['primary'],
      accentColor: colorOption['accent'],
      colorIndex: colorIndex,
    ));
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final newDark = !state.isDark;
    await prefs.setBool('isDark', newDark);
    emit(state.copyWith(isDark: newDark));
  }

  Future<void> changeColor(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('colorIndex', index);
    final colorOption = AppColors.colorOptions[index];
    emit(state.copyWith(
      primaryColor: colorOption['primary'],
      accentColor: colorOption['accent'],
      colorIndex: index,
    ));
  }

  ThemeData get themeData => state.isDark ? _darkTheme : _lightTheme;

  ThemeData get _lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: state.primaryColor,
          secondary: state.accentColor,
          surface: AppColors.cardLight,
        ),
        scaffoldBackgroundColor: AppColors.backgroundLight,
        fontFamily: 'Cairo',
        appBarTheme: AppBarTheme(
          backgroundColor: state.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardLight,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );

  ThemeData get _darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: state.accentColor,
          secondary: state.primaryColor,
          surface: AppColors.cardDark,
        ),
        scaffoldBackgroundColor: AppColors.backgroundDark,
        fontFamily: 'Cairo',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.cardDark,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardDark,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}
