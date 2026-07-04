part of 'home_cubit.dart';

abstract class HomeState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<ChurchModel> churches;
  final ChurchModel? featured;
  final String currentFilter;
  final Position? position;

  HomeLoaded({
    required this.churches,
    this.featured,
    required this.currentFilter,
    this.position,
  });

  @override
  List<Object?> get props => [churches, featured, currentFilter, position];
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
