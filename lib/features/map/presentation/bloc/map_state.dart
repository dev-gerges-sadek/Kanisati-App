part of 'map_bloc.dart';

abstract class MapState extends Equatable {
  @override List<Object?> get props => [];
}

class MapInitial extends MapState {}
class MapLoading extends MapState {}

class MapLoaded extends MapState {
  final List<ChurchModel> churches;
  final LatLng userPosition;
  final bool hasRealLocation;
  final ChurchModel? selected;

   MapLoaded({
    required this.churches,
    required this.userPosition,
    required this.hasRealLocation,
    this.selected,
  });

  MapLoaded copyWith({ChurchModel? selected, bool clearSelected = false}) =>
      MapLoaded(
        churches: churches,
        userPosition: userPosition,
        hasRealLocation: hasRealLocation,
        selected: clearSelected ? null : selected ?? this.selected,
      );

  @override
  List<Object?> get props => [churches, userPosition, hasRealLocation, selected];
}

class MapError extends MapState {
  final String message;
   MapError(this.message);
  @override List<Object?> get props => [message];
}
