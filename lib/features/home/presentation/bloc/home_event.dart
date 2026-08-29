part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadChurchesEvent extends HomeEvent {}

class FilterChurchesEvent extends HomeEvent {
  final String filter;
  FilterChurchesEvent(this.filter);
  @override
  List<Object?> get props => [filter];
}

class SearchChurchesEvent extends HomeEvent {
  final String query;
  SearchChurchesEvent(this.query);
  @override
  List<Object?> get props => [query];
}
