import 'package:geolocator/geolocator.dart';
import '../models/church_model.dart';
import '../datasources/church_remote_data_source.dart';
import '../datasources/firestore_church_data_source.dart';
import '../datasources/church_local_cache.dart';
import '../../../../core/errors/church_exceptions.dart';

class ChurchRepository {
  final ChurchRemoteDataSource _remote;
  final ChurchLocalCache _cache;
  List<ChurchModel>? _memoryCache;

  ChurchRepository({
    ChurchRemoteDataSource? remoteDataSource,
    ChurchLocalCache? cache,
  })  : _remote = remoteDataSource ?? FirestoreChurchDataSource(),
        _cache = cache ?? ChurchLocalCache();

  Future<List<ChurchModel>> getAllChurches({bool forceRefresh = false}) async {
    if (!forceRefresh && _memoryCache != null) return _memoryCache!;

    try {
      final churches = await _remote.fetchAllChurches();
      _memoryCache = churches;
      unawaited(_cache.save(churches));
      return churches;
    } on ChurchDataException {
      final cached = await _cache.read();
      if (cached != null && cached.isNotEmpty) {
        _memoryCache = cached;
        return cached;
      }
      rethrow;
    }
  }

  Future<List<ChurchModel>> getByDenomination(String d) async {
    final all = await getAllChurches();
    return all.where((c) => c.denomination == d).toList();
  }

  Future<List<ChurchModel>> getHistoric() async {
    final all = await getAllChurches();
    return all.where((c) => c.isHistoric).toList();
  }

  Future<List<ChurchModel>> getNearby(double lat, double lng) async {
    final all = await getAllChurches();
    for (final c in all) {
      c.distanceKm = Geolocator.distanceBetween(lat, lng, c.latitude, c.longitude) / 1000;
    }
    final sorted = List<ChurchModel>.from(all);
    sorted.sort((a, b) => (a.distanceKm ?? 999).compareTo(b.distanceKm ?? 999));
    return sorted;
  }

  Future<List<ChurchModel>> searchChurches(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllChurches();

    try {
      final remoteResults = await _remote.searchChurches(q);
      if (remoteResults.isNotEmpty) return remoteResults;
    } on ChurchDataException {
      // fall through to local search
    }

    final all = await getAllChurches();
    return all.where((c) {
      final haystack = [
        c.nameAr, c.nameEn, c.areaAr, c.areaEn,
        c.addressAr, c.addressEn, c.denomination,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  Future<ChurchModel?> getById(String id) async {
    final all = await getAllChurches();
    for (final c in all) {
      if (c.id == id) return c;
    }
    return _remote.fetchChurchById(id);
  }

  Stream<List<ChurchModel>> watchAllChurches() => _remote.watchAllChurches();

  void invalidateCache() => _memoryCache = null;
}

void unawaited(Future<void> future) {}
