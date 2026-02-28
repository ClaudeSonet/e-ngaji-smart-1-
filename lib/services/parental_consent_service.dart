import 'package:cloud_firestore/cloud_firestore.dart';

class ParentalConsentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Record parental consent for a child account
  Future<void> recordConsent(String childUserId, String parentEmail, bool consentGiven) async {
    await _db.collection('parental_consents').add({
      'childUserId': childUserId,
      'parentEmail': parentEmail,
      'consentGiven': consentGiven,
      'recordedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Check if child has valid parental consent
  Future<bool> hasConsent(String childUserId) async {
    final snap = await _db
        .collection('parental_consents')
        .where('childUserId', isEqualTo: childUserId)
        .where('consentGiven', isEqualTo: true)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }
}
