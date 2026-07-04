part of 'theme_cubit.dart';

class ThemeState extends Equatable {
  final bool isDark;
  final Color primaryColor;
  final Color accentColor;
  final int colorIndex;

  const ThemeState({
    required this.isDark,
    required this.primaryColor,
    required this.accentColor,
    required this.colorIndex,
  });

  ThemeState copyWith({
    bool? isDark,
    Color? primaryColor,
    Color? accentColor,
    int? colorIndex,
  }) {
    return ThemeState(
      isDark: isDark ?? this.isDark,
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }

  @override
  List<Object> get props => [isDark, primaryColor, accentColor, colorIndex];
}
