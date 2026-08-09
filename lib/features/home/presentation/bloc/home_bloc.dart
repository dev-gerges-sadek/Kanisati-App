import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/church_model.dart';
import '../../data/repositories/church_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ChurchRepository _repo;
  List<ChurchModel> _all = [];
  String _filter = 'all';
  Position? _position;

  HomeBloc(this._repo) : super(HomeInitial()) {
    on<LoadChurchesEvent>(_onLoad);
    on<FilterChurchesEvent>(_onFilter);
  }

  Future<void> _onLoad(LoadChurchesEvent e, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      await _getLocation();
      _all = await _repo.getAllChurches();
      if (_position != null) {
        for (final c in _all) {
          c.distanceKm = Geolocator.distanceBetween(
                  _position!.latitude, _position!.longitude,
                  c.latitude, c.longitude) /
              1000;
        }
        _all.sort((a, b) =>
            (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
      }
      _emitLoaded(emit);
    } catch (err) {
      emit(HomeError(err.toString()));
    }
  }

  void _onFilter(FilterChurchesEvent e, Emitter<HomeState> emit) {
    _filter = e.filter;
    _emitLoaded(emit);
  }

  void _emitLoaded(Emitter<HomeState> emit) {
    List<ChurchModel> filtered;
    switch (_filter) {
      case 'orthodox':   filtered = _all.where((c) => c.denomination == 'orthodox').toList(); break;
      case 'catholic':   filtered = _all.where((c) => c.denomination == 'catholic').toList(); break;
      case 'evangelical':filtered = _all.where((c) => c.denomination == 'evangelical').toList(); break;
      case 'historic':   filtered = _all.where((c) => c.isHistoric).toList(); break;
      default:           filtered = _all;
    }
    emit(HomeLoaded(
      churches: filtered,
      featured: _all.isNotEmpty ? _all.first : null,
      currentFilter: _filter,
      position: _position,
    ));
  }

  Future<void> _getLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) return;
      }
      _position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (_) {}
  }
}
