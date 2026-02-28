import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fetch basic list of ayat for a given juz (demo)
  Future<List<Map<String, dynamic>>> getAyatInJuz(int juz) async {
    final snap = await _db.collection('quran').doc('juz_$juz').collection('ayat').orderBy('number').get();
    return snap.docs.map((d) => d.data()).toList();
  }

  /// Upload a submission record (audio URL should be stored in Storage and then referenced here)
  Future<DocumentReference> createSubmission(Map<String, dynamic> data) async {
    final ref = await _db.collection('submissions').add({
      ...data,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref;
  }

  /// Get submission result
  Future<Map<String, dynamic>?> getSubmissionResult(String id) async {
    final doc = await _db.collection('submissions').doc(id).get();
    return doc.exists ? doc.data() : null;
  }
}
