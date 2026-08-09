part of 'map_bloc.dart';

abstract class MapEvent extends Equatable {
  @override List<Object?> get props => [];
}

class LoadMapEvent extends MapEvent {}

class SelectChurchEvent extends MapEvent {
  final ChurchModel church;
  SelectChurchEvent(this.church);
  @override List<Object?> get props => [church.id];
}

class ClearSelectionEvent extends MapEvent {}
