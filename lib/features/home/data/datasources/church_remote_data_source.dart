import '../models/church_model.dart';

abstract class ChurchRemoteDataSource {
  Future<List<ChurchModel>> fetchAllChurches();
  Future<List<ChurchModel>> searchChurches(String query);
  Future<ChurchModel?> fetchChurchById(String id);
  Stream<List<ChurchModel>> watchAllChurches();
}
