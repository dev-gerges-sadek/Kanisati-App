part of 'settings_bloc.dart';

abstract class SettingsEvent extends Equatable {
  @override List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class ChangeLanguageEvent extends SettingsEvent {
  final String langCode;
  ChangeLanguageEvent(this.langCode);
  @override List<Object?> get props => [langCode];
}

class ToggleThemeEvent extends SettingsEvent {}

class ChangeColorEvent extends SettingsEvent {
  final int index;
  ChangeColorEvent(this.index);
  @override List<Object?> get props => [index];
}
