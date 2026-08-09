import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_colors.dart';

part 'settings_event.dart';
part 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc()
      : super(const SettingsState(
          locale: Locale('ar'),
          isArabic: true,
          isDark: false,
          primaryColor: AppColors.primaryBlue,
          accentColor: AppColors.primaryGold,
          colorIndex: 0,
        )) {
    on<LoadSettingsEvent>(_onLoad);
    on<ChangeLanguageEvent>(_onLang);
    on<ToggleThemeEvent>(_onTheme);
    on<ChangeColorEvent>(_onColor);
  }

  Future<void> _onLoad(LoadSettingsEvent e, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('lang') ?? 'ar';
    final dark = prefs.getBool('isDark') ?? false;
    final colorIdx = prefs.getInt('colorIndex') ?? 0;
    final opt = AppColors.colorOptions[colorIdx];
    emit(state.copyWith(
      locale: Locale(lang),
      isArabic: lang == 'ar',
      isDark: dark,
      primaryColor: opt['primary'] as Color,
      accentColor: opt['accent'] as Color,
      colorIndex: colorIdx,
    ));
  }

  Future<void> _onLang(ChangeLanguageEvent e, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', e.langCode);
    emit(state.copyWith(locale: Locale(e.langCode), isArabic: e.langCode == 'ar'));
  }

  Future<void> _onTheme(ToggleThemeEvent e, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final newDark = !state.isDark;
    await prefs.setBool('isDark', newDark);
    emit(state.copyWith(isDark: newDark));
  }

  Future<void> _onColor(ChangeColorEvent e, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('colorIndex', e.index);
    final opt = AppColors.colorOptions[e.index];
    emit(state.copyWith(
      primaryColor: opt['primary'] as Color,
      accentColor: opt['accent'] as Color,
      colorIndex: e.index,
    ));
  }
}
