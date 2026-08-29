import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/church_model.dart';

class ChurchLocalCache {
  static const _kChurchesKey = 'cache_churches_v1';
  static const _kTimestampKey = 'cache_churches_ts_v1';

  Future<void> save(List<ChurchModel> churches) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(churches.map((c) => {'id': c.id, ...c.toMap()}).toList());
    await prefs.setString(_kChurchesKey, raw);
    await prefs.setInt(_kTimestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<List<ChurchModel>?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kChurchesKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List;
    return list
        .map((m) => ChurchModel.fromMap(m as Map<String, dynamic>, m['id'] as String))
        .toList();
  }

  Future<Duration?> age() async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt(_kTimestampKey);
    if (ts == null) return null;
    return DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ts));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kChurchesKey);
    await prefs.remove(_kTimestampKey);
  }
}
