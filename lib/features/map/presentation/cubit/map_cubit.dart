import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../../home/data/models/church_model.dart';
import '../../../home/data/repositories/church_repository.dart';
part 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  final ChurchRepository _repository;

  MapCubit(this._repository) : super(MapInitial());

  ChurchModel? selectedChurch;

  Future<void> loadMap() async {
    emit(MapLoading());
    try {
      LatLng? userPos;
      try {
        bool ok = await Geolocator.isLocationServiceEnabled();
        if (ok) {
          var perm = await Geolocator.checkPermission();
          if (perm == LocationPermission.denied) {
            perm = await Geolocator.requestPermission();
          }
          if (perm != LocationPermission.denied &&
              perm != LocationPermission.deniedForever) {
            final pos = await Geolocator.getCurrentPosition();
            userPos = LatLng(pos.latitude, pos.longitude);
          }
        }
      } catch (_) {}

      final churches = await _repository.getAllChurches();
      emit(MapLoaded(
        churches: churches,
        userPosition: userPos ?? const LatLng(30.0444, 31.2357), // Cairo center
        hasRealLocation: userPos != null,
      ));
    } catch (e) {
      emit(MapError(e.toString()));
    }
  }

  void selectChurch(ChurchModel? church) {
    selectedChurch = church;
    final current = state;
    if (current is MapLoaded) {
      emit(current.copyWith(selectedChurch: church));
    }
  }
}
