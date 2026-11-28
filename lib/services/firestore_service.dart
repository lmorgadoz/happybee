import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child_model.dart';
import '../models/brushing_session_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ChildModel>> getChildrenStream(String apoderadoUid) {
    return _db
        .collection('children')
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChildModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> createChild(ChildModel child) async {
    await _db.collection('children').add(child.toMap());
  }

  Future<void> updateChild(ChildModel child) async {
    await _db.collection('children').doc(child.id).update(child.toMap());
  }

  Future<void> saveBrushingSession(BrushingSessionModel session) async {
    await _db.collection('brushing_sessions').add(session.toMap());
  }

  Stream<List<BrushingSessionModel>> getSessionsStream(String apoderadoUid) {
    return _db
        .collection('brushing_sessions')
        .where('apoderadoUid', isEqualTo: apoderadoUid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => BrushingSessionModel.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.fecha.compareTo(a.fecha));
      return list;
    });
  }
}