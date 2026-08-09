import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../home/data/models/church_model.dart';
import '../../../home/data/repositories/church_repository.dart';

part 'map_event.dart';
part 'map_state.dart';

// Cairo center — default when GPS unavailable
const _cairoCentre = LatLng(30.0444, 31.2357);

class MapBloc extends Bloc<MapEvent, MapState> {
  final ChurchRepository _repo;

  MapBloc(this._repo) : super(MapInitial()) {
    on<LoadMapEvent>(_onLoad);
    on<SelectChurchEvent>(_onSelect);
    on<ClearSelectionEvent>(_onClear);
  }

  Future<void> _onLoad(LoadMapEvent e, Emitter<MapState> emit) async {
    emit(MapLoading());
    try {
      LatLng userPos = _cairoCentre;
      bool hasReal = false;

      try {
        if (await Geolocator.isLocationServiceEnabled()) {
          var perm = await Geolocator.checkPermission();
          if (perm == LocationPermission.denied) {
            perm = await Geolocator.requestPermission();
          }
          if (perm != LocationPermission.denied &&
              perm != LocationPermission.deniedForever) {
            final pos = await Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.high);
            userPos = LatLng(pos.latitude, pos.longitude);
            hasReal = true;
          }
        }
      } catch (_) {}

      final churches = await _repo.getAllChurches();
      emit(MapLoaded(
        churches: churches,
        userPosition: userPos,
        hasRealLocation: hasReal,
      ));
    } catch (err) {
      emit(MapError(err.toString()));
    }
  }

  void _onSelect(SelectChurchEvent e, Emitter<MapState> emit) {
    final s = state;
    if (s is MapLoaded) emit(s.copyWith(selected: e.church));
  }

  void _onClear(ClearSelectionEvent e, Emitter<MapState> emit) {
    final s = state;
    if (s is MapLoaded) emit(s.copyWith(clearSelected: true));
  }
}
