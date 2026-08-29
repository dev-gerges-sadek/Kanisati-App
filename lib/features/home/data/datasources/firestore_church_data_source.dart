import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/church_model.dart';
import 'church_remote_data_source.dart';
import '../../../../core/errors/church_exceptions.dart';

class FirestoreChurchDataSource implements ChurchRemoteDataSource {
  final FirebaseFirestore _db;
  static const String collectionPath = 'churches';

  FirestoreChurchDataSource({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(collectionPath);

  ChurchModel _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      ChurchModel.fromMap(doc.data() ?? {}, doc.id);

  @override
  Future<List<ChurchModel>> fetchAllChurches() async {
    try {
      final snap = await _col.orderBy('nameEn').get();
      return snap.docs.map(_fromDoc).toList();
    } on FirebaseException catch (e) {
      throw BackendUnavailableException('firestore_error: ${e.code}', e);
    }
  }

  @override
  Stream<List<ChurchModel>> watchAllChurches() {
    return _col.orderBy('nameEn').snapshots().map(
          (snap) => snap.docs.map(_fromDoc).toList(),
        );
  }

  @override
  Future<ChurchModel?> fetchChurchById(String id) async {
    try {
      final doc = await _col.doc(id).get();
      if (!doc.exists) return null;
      return _fromDoc(doc);
    } on FirebaseException catch (e) {
      throw BackendUnavailableException('firestore_error: ${e.code}', e);
    }
  }

  @override
  Future<List<ChurchModel>> searchChurches(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return fetchAllChurches();

    try {
      final snap = await _col
          .where('searchKeywords', arrayContains: normalized)
          .limit(30)
          .get();
      return snap.docs.map(_fromDoc).toList();
    } on FirebaseException catch (e) {
      throw BackendUnavailableException('firestore_error: ${e.code}', e);
    }
  }
}
