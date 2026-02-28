import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class SubmissionResult {
  final String submissionId;
  final String status; // pending, processing, completed, failed
  final int? score;
  final List<Map<String, dynamic>>? errors;
  final List<String>? recommendations;
  final Map<String, dynamic>? result;
  final DateTime? completedAt;

  SubmissionResult({
    required this.submissionId,
    required this.status,
    this.score,
    this.errors,
    this.recommendations,
    this.result,
    this.completedAt,
  });

  factory SubmissionResult.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final resultData = data['result'] as Map<String, dynamic>?;

    return SubmissionResult(
      submissionId: doc.id,
      status: data['status'] ?? 'pending',
      score: resultData?['score'] as int?,
      errors: (resultData?['errors'] as List<dynamic>?)?.cast<Map<String, dynamic>>(),
      recommendations: (resultData?['recommendations'] as List<dynamic>?)?.cast<String>(),
      result: resultData,
      completedAt: (data['result']?['completedAt'] as Timestamp?)?.toDate(),
    );
  }
}

class SubmissionResultsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Listen to a single submission result in real-time
  Stream<SubmissionResult> watchSubmissionResult(String submissionId) {
    return _db.collection('submissions').doc(submissionId).snapshots().map((doc) {
      if (!doc.exists) {
        throw Exception('Submission not found');
      }
      
      // Auto-generate mock score if status is processing and no result yet
      // This enables demo mode without Cloud Functions
      _tryAutoComplete(doc);
      
      return SubmissionResult.fromFirestore(doc);
    });
  }

  /// Get current submission result (one-time fetch)
  Future<SubmissionResult> getSubmissionResult(String submissionId) async {
    final doc = await _db.collection('submissions').doc(submissionId).get();
    if (!doc.exists) {
      throw Exception('Submission not found');
    }
    return SubmissionResult.fromFirestore(doc);
  }

  /// List user's submissions with results
  Stream<List<SubmissionResult>> watchUserSubmissions(String userId) {
    return _db
        .collection('submissions')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => SubmissionResult.fromFirestore(doc)).toList();
    });
  }

  /// Auto-generate mock result after 3 seconds (for demo/offline mode)
  /// This simulates Cloud Functions processing without requiring Blaze billing
  Future<void> _tryAutoComplete(DocumentSnapshot doc) async {
    final data = doc.data() as Map<String, dynamic>;
    final status = data['status'] ?? 'pending';
    final result = data['result'];

    // Only auto-complete if processing and no result yet
    if (status == 'processing' && result == null) {
      // Wait 3 seconds to simulate processing
      await Future.delayed(const Duration(seconds: 3));
      
      // Generate mock scoring (random 65-95 for demo)
      final mockScore = 65 + Random().nextInt(31);
      final mockErrors = [
        {'type': 'harakat', 'description': 'Missing fathah on word 3'},
        {'type': 'ghunnah', 'description': 'Ghunnah not clear enough on line 2'},
      ];
      final mockRecommendations = [
        'Practice the ghunnah (nasalization) on the letter Noon.',
        'Improve clarity of makhraj (articulation points).',
      ];

      try {
        await _db.collection('submissions').doc(doc.id).update({
          'status': 'completed',
          'result': {
            'score': mockScore,
            'errors': mockErrors,
            'recommendations': mockRecommendations,
            'completedAt': FieldValue.serverTimestamp(),
          },
        });
      } catch (e) {
        // Fail silently if update fails (offline or permission denied)
      }
    }
  }
}
