part of 'settings_bloc.dart';

class SettingsState extends Equatable {
  final Locale locale;
  final bool isArabic;
  final bool isDark;
  final Color primaryColor;
  final Color accentColor;
  final int colorIndex;

  const SettingsState({
    required this.locale,
    required this.isArabic,
    required this.isDark,
    required this.primaryColor,
    required this.accentColor,
    required this.colorIndex,
  });

  SettingsState copyWith({
    Locale? locale,
    bool? isArabic,
    bool? isDark,
    Color? primaryColor,
    Color? accentColor,
    int? colorIndex,
  }) =>
      SettingsState(
        locale: locale ?? this.locale,
        isArabic: isArabic ?? this.isArabic,
        isDark: isDark ?? this.isDark,
        primaryColor: primaryColor ?? this.primaryColor,
        accentColor: accentColor ?? this.accentColor,
        colorIndex: colorIndex ?? this.colorIndex,
      );

  ThemeData get themeData => isDark ? _dark : _light;

  ThemeData get _light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.light(
          primary: primaryColor,
          secondary: accentColor,
          surface: Colors.white,
          background: const Color(0xFFF8F5EE),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F5EE),
        fontFamily: 'Cairo',
        appBarTheme: AppBarTheme(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 0),
        cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 3,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
      );

  ThemeData get _dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: accentColor,
          secondary: primaryColor,
          surface: const Color(0xFF1A2D4F),
          background: const Color(0xFF0F1F3D),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F1F3D),
        fontFamily: 'Cairo',
        appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1A2D4F),
            foregroundColor: Colors.white,
            elevation: 0),
        cardTheme: CardThemeData(
            color: const Color(0xFF1A2D4F),
            elevation: 3,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16))),
      );

  @override
  List<Object?> get props =>
      [locale, isArabic, isDark, primaryColor, accentColor, colorIndex];
}
