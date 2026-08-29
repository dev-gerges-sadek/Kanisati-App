import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/models/church_model.dart';
import '../../data/repositories/church_repository.dart';
import '../../../../core/errors/church_exceptions.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ChurchRepository _repo;
  List<ChurchModel> _all = [];
  String _filter = 'all';
  String _query = '';
  Position? _position;

  HomeBloc(this._repo) : super(HomeInitial()) {
    on<LoadChurchesEvent>(_onLoad);
    on<FilterChurchesEvent>(_onFilter);
    on<SearchChurchesEvent>(_onSearch);
  }

  Future<void> _onLoad(LoadChurchesEvent e, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      await _getLocation();
      _all = await _repo.getAllChurches();
      _applyDistances();
      await _emitFiltered(emit);
    } catch (err) {
      emit(HomeError(_friendlyMessage(err)));
    }
  }

  void _onFilter(FilterChurchesEvent e, Emitter<HomeState> emit) async {
    _filter = e.filter;
    await _emitFiltered(emit);
  }

  Future<void> _onSearch(SearchChurchesEvent e, Emitter<HomeState> emit) async {
    _query = e.query.trim();
    try {
      if (_query.isEmpty) {
        await _emitFiltered(emit);
        return;
      }
      final results = await _repo.searchChurches(_query);
      emit(HomeLoaded(
        churches: results,
        featured: null,
        currentFilter: _filter,
        position: _position,
        searchQuery: _query,
      ));
    } catch (err) {
      emit(HomeError(_friendlyMessage(err)));
    }
  }

  Future<void> _emitFiltered(Emitter<HomeState> emit) async {
    List<ChurchModel> filtered;
    switch (_filter) {
      case 'orthodox':    filtered = _all.where((c) => c.denomination == 'orthodox').toList(); break;
      case 'catholic':    filtered = _all.where((c) => c.denomination == 'catholic').toList(); break;
      case 'evangelical': filtered = _all.where((c) => c.denomination == 'evangelical').toList(); break;
      case 'historic':    filtered = _all.where((c) => c.isHistoric).toList(); break;
      default:            filtered = _all;
    }
    emit(HomeLoaded(
      churches: filtered,
      featured: _all.isNotEmpty ? _all.first : null,
      currentFilter: _filter,
      position: _position,
      searchQuery: _query,
    ));
  }

  void _applyDistances() {
    if (_position == null) return;
    for (final c in _all) {
      c.distanceKm = Geolocator.distanceBetween(
              _position!.latitude, _position!.longitude, c.latitude, c.longitude) /
          1000;
    }
    _all.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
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

  String _friendlyMessage(Object err) {
    if (err is NoNetworkException) return 'no_network';
    if (err is BackendUnavailableException) return 'backend_unavailable';
    return err.toString();
  }
}
