import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;
  late Map<String, String> _s;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations)!;

  static const LocalizationsDelegate<AppLocalizations> delegate = _Delegate();

  Future<bool> load() async {
    final json = await rootBundle
        .loadString('lib/core/localization/l10n/${locale.languageCode}.json');
    final map = jsonDecode(json) as Map<String, dynamic>;
    _s = map.map((k, v) => MapEntry(k, v.toString()));
    return true;
  }

  String t(String key) => _s[key] ?? key;

  // App
  String get appName          => t('appName');
  String get aboutVersion     => t('aboutVersion');
  String get aboutTagline     => t('aboutTagline');
  String get loading          => t('loading');
  String get retry            => t('retry');

  // Greetings
  String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return t('greetingMorning');
    if (h < 17) return t('greetingAfternoon');
    return t('greetingEvening');
  }

  // Home
  String get featuredChurch   => t('featuredChurch');
  String get allChurches      => t('allChurches');
  String get filterAll        => t('filterAll');
  String get filterOrthodox   => t('filterOrthodox');
  String get filterCatholic   => t('filterCatholic');
  String get filterEvang      => t('filterEvangelical');
  String get filterHistoric   => t('filterHistoric');
  String get errorNoChurches  => t('errorNoChurches');
  String get nearestChurch    => t('nearestChurch');

  // Details
  String get massTime         => t('massTime');
  String get miracles         => t('miracles');
  String get history          => t('history');
  String get directions       => t('directions');
  String get callChurch       => t('callChurch');
  String get distance         => t('distance');
  String get details          => t('details');
  String get viewOnWikipedia  => t('viewOnWikipedia');
  String get tapImageWiki     => t('tapImageWiki');
  String get areaLabel        => t('areaLabel');
  String get ratingLabel      => t('ratingLabel');
  String get distanceLabel    => t('distanceLabel');
  String get denomination     => t('denomination');
  String get historic         => t('historic');
  String get miraculousChurch => t('miraculousChurch');
  String get noImageAvailable => t('noImageAvailable');

  // Denomination labels
  String get orthodox         => t('orthodox');
  String get catholic         => t('catholic');
  String get evangelical      => t('evangelical');

  String denominationLabel(String denom) {
    switch (denom) {
      case 'orthodox':    return orthodox;
      case 'catholic':    return catholic;
      case 'evangelical': return evangelical;
      default:            return denom;
    }
  }

  // Map
  String get mapTitle         => t('mapTitle');
  String get errorLocation    => t('errorLocation');
  String get myLocation       => t('myLocation');
  String get tapMarkerHint    => t('tapMarkerHint');
  String get navigateTo       => t('navigateTo');

  // Settings
  String get settingsTitle    => t('settingsTitle');
  String get settingsLanguage => t('settingsLanguage');
  String get settingsTheme    => t('settingsTheme');
  String get settingsColor    => t('settingsColor');
  String get settingsDark     => t('settingsDark');
  String get settingsLight    => t('settingsLight');
  String get settingsAbout    => t('settingsAbout');

  // Search & AI chat
  String get searchHint       => t('searchHint');
  String get errorNoResults   => t('errorNoResults');
  String get aiChatTitle      => t('aiChatTitle');
  String get aiChatHint       => t('aiChatHint');
  String get aiChatDisclaimer => t('aiChatDisclaimer');
  String get aiChatSend       => t('aiChatSend');
  String get aiChatThinking   => t('aiChatThinking');
  String get aiChatError      => t('aiChatError');
  String get aiChatUnknown    => t('aiChatUnknown');
  String get verifiedDataBadge   => t('verifiedDataBadge');
  String get unverifiedDataBadge => t('unverifiedDataBadge');
}

class _Delegate extends LocalizationsDelegate<AppLocalizations> {
  const _Delegate();
  @override
  bool isSupported(Locale l) => ['ar', 'en'].contains(l.languageCode);
  @override
  Future<AppLocalizations> load(Locale l) async {
    final loc = AppLocalizations(l);
    await loc.load();
    return loc;
  }
  @override
  bool shouldReload(_Delegate old) => false;
}
