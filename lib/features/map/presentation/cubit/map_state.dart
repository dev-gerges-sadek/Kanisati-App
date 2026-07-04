part of 'map_cubit.dart';

abstract class MapState extends Equatable {
  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {}

class MapLoading extends MapState {}

class MapLoaded extends MapState {
  final List<ChurchModel> churches;
  final LatLng userPosition;
  final bool hasRealLocation;
  final ChurchModel? selectedChurch;

  MapLoaded({
    required this.churches,
    required this.userPosition,
    required this.hasRealLocation,
    this.selectedChurch,
  });

  MapLoaded copyWith({
    List<ChurchModel>? churches,
    LatLng? userPosition,
    bool? hasRealLocation,
    ChurchModel? selectedChurch,
  }) {
    return MapLoaded(
      churches: churches ?? this.churches,
      userPosition: userPosition ?? this.userPosition,
      hasRealLocation: hasRealLocation ?? this.hasRealLocation,
      selectedChurch: selectedChurch,
    );
  }

  @override
  List<Object?> get props =>
      [churches, userPosition, hasRealLocation, selectedChurch];
}

class MapError extends MapState {
  final String message;
  MapError(this.message);
  @override
  List<Object?> get props => [message];
}
