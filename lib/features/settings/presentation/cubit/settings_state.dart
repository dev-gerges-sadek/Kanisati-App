part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  final Locale locale;
  final bool isArabic;

  const SettingsState({required this.locale, required this.isArabic});

  SettingsState copyWith({Locale? locale, bool? isArabic}) {
    return SettingsState(
      locale: locale ?? this.locale,
      isArabic: isArabic ?? this.isArabic,
    );
  }

  @override
  List<Object> get props => [locale, isArabic];
}
