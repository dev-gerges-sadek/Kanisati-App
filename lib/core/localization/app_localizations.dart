import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  late Map<String, String> _strings;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    final jsonString = await rootBundle
        .loadString('lib/core/localization/l10n/${locale.languageCode}.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    _strings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
    return true;
  }

  String translate(String key) => _strings[key] ?? key;

  String get appName => translate('appName');
  String get appTagline => translate('appTagline');
  String get featuredChurch => translate('featuredChurch');
  String get nearestChurch => translate('nearestChurch');
  String get allChurches => translate('allChurches');
  String get filterAll => translate('filterAll');
  String get filterOrthodox => translate('filterOrthodox');
  String get filterCatholic => translate('filterCatholic');
  String get filterEvangelical => translate('filterEvangelical');
  String get filterHistoric => translate('filterHistoric');
  String get massTime => translate('massTime');
  String get miracles => translate('miracles');
  String get history => translate('history');
  String get gallery => translate('gallery');
  String get directions => translate('directions');
  String get callChurch => translate('callChurch');
  String get distance => translate('distance');
  String get denomination => translate('denomination');
  String get historicChurch => translate('historicChurch');
  String get settingsTitle => translate('settingsTitle');
  String get settingsLanguage => translate('settingsLanguage');
  String get settingsTheme => translate('settingsTheme');
  String get settingsColor => translate('settingsColor');
  String get settingsDark => translate('settingsDark');
  String get settingsLight => translate('settingsLight');
  String get settingsAbout => translate('settingsAbout');
  String get aboutDesc => translate('aboutDesc');
  String get mapTitle => translate('mapTitle');
  String get errorLocation => translate('errorLocation');
  String get errorNoChurches => translate('errorNoChurches');
  String get loading => translate('loading');
  String get search => translate('search');
  String get arabic => translate('arabic');
  String get english => translate('english');
  String get km => translate('km');

  String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return translate('greetingMorning');
    if (hour < 17) return translate('greetingAfternoon');
    return translate('greetingEvening');
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
