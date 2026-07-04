import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/church_model.dart';
import '../../data/repositories/church_repository.dart';
part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final ChurchRepository _repository;

  HomeCubit(this._repository) : super(HomeInitial());

  String _currentFilter = 'all';
  List<ChurchModel> _allChurches = [];
  Position? _position;

  Future<void> loadChurches() async {
    emit(HomeLoading());
    try {
      await _getUserLocation();
      _allChurches = await _repository.getAllChurches();
      if (_position != null) {
        for (final c in _allChurches) {
          c.distanceKm = Geolocator.distanceBetween(
                  _position!.latitude, _position!.longitude,
                  c.latitude, c.longitude) /
              1000;
        }
        _allChurches.sort((a, b) =>
            (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
      }
      _emitLoaded();
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void filterChurches(String filter) {
    _currentFilter = filter;
    _emitLoaded();
  }

  void _emitLoaded() {
    List<ChurchModel> filtered;
    switch (_currentFilter) {
      case 'orthodox':
        filtered = _allChurches.where((c) => c.denomination == 'orthodox').toList();
        break;
      case 'catholic':
        filtered = _allChurches.where((c) => c.denomination == 'catholic').toList();
        break;
      case 'evangelical':
        filtered = _allChurches.where((c) => c.denomination == 'evangelical').toList();
        break;
      case 'historic':
        filtered = _allChurches.where((c) => c.isHistoric).toList();
        break;
      default:
        filtered = _allChurches;
    }

    final featured = _allChurches.isNotEmpty ? _allChurches.first : null;
    emit(HomeLoaded(
      churches: filtered,
      featured: featured,
      currentFilter: _currentFilter,
      position: _position,
    ));
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      _position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (_) {}
  }
}
