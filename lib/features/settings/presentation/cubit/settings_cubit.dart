import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit()
      : super(const SettingsState(locale: Locale('ar'), isArabic: true));

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('lang') ?? 'ar';
    emit(state.copyWith(
      locale: Locale(langCode),
      isArabic: langCode == 'ar',
    ));
  }

  Future<void> changeLanguage(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', langCode);
    emit(state.copyWith(
      locale: Locale(langCode),
      isArabic: langCode == 'ar',
    ));
  }

  void toggleLanguage() {
    final newLang = state.isArabic ? 'en' : 'ar';
    changeLanguage(newLang);
  }
}
