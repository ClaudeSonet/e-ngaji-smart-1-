import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_progress_model.dart';

class AchievementService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Check & award badges untuk siswa
  Future<void> checkAndAwardBadges(String userId) async {
    try {
      final userProgress = await getUserProgress(userId);
      if (userProgress == null) return;

      final userBadgesRef = _db.collection('users').doc(userId).collection('badges');

      // Check submission-based badges
      if (userProgress.totalSubmissions >= 1) {
        await _awardBadgeIfNotExists(userBadgesRef, 'first_submission');
      }
      if (userProgress.totalSubmissions >= 5) {
        await _awardBadgeIfNotExists(userBadgesRef, 'five_submissions');
      }
      if (userProgress.totalSubmissions >= 20) {
        await _awardBadgeIfNotExists(userBadgesRef, 'twenty_submissions');
      }

      // Check score-based badges
      if (userProgress.averageScore >= 100) {
        await _awardBadgeIfNotExists(userBadgesRef, 'perfect_score');
      }

      // Check hafalan-based badges
      if (userProgress.hafalanAyat >= 300) {
        // ~5 juz
        await _awardBadgeIfNotExists(userBadgesRef, 'hafalan_5');
      }
      if (userProgress.hafalanAyat >= 600) {
        // ~10 juz
        await _awardBadgeIfNotExists(userBadgesRef, 'hafalan_10');
      }
    } catch (e) {
      print('Error checking badges: $e');
    }
  }

  /// Award badge if user doesn't have it
  Future<void> _awardBadgeIfNotExists(CollectionReference ref, String badgeId) async {
    final snapshot = await ref.where('badge_id', isEqualTo: badgeId).limit(1).get();

    if (snapshot.docs.isEmpty) {
      await ref.add({
        'badge_id': badgeId,
        'awarded_at': FieldValue.serverTimestamp(),
      });
      print('✓ Badge awarded: $badgeId');
    }
  }

  /// Get user's badges
  Future<List<AchievementBadge>> getUserBadges(String userId) async {
    try {
      final snapshot =
          await _db.collection('users').doc(userId).collection('badges').get();

      final badgeIds = snapshot.docs.map((doc) => doc['badge_id'] as String).toList();

      return kBadges.where((badge) => badgeIds.contains(badge.id)).toList();
    } catch (e) {
      print('Error fetching user badges: $e');
      return [];
    }
  }

  /// Get user progress
  Future<StudentProgress?> getUserProgress(String userId) async {
    try {
      final doc = await _db.collection('user_progress').doc(userId).get();

      if (!doc.exists) return null;

      return StudentProgress.fromJson(doc.data() ?? {});
    } catch (e) {
      print('Error fetching user progress: $e');
      return null;
    }
  }

  /// Update user progress after submission
  Future<void> updateUserProgress({
    required String userId,
    required int newScore,
    required String surahName,
    required int hafalanAyatCount,
  }) async {
    try {
      final progressRef = _db.collection('user_progress').doc(userId);
      final currentProgress = await getUserProgress(userId);

      // Calculate new average
      int totalSubmissions = (currentProgress?.totalSubmissions ?? 0) + 1;
      double currentTotal = (currentProgress?.averageScore ?? 0) * (totalSubmissions - 1);
      double newAverage = (currentTotal + newScore) / totalSubmissions;

      final updatedSurahs = [...(currentProgress?.completedSurahs ?? [])];
      if (!updatedSurahs.contains(surahName)) {
        updatedSurahs.add(surahName);
      }

      await progressRef.set({
        'total_submissions': totalSubmissions,
        'average_score': newAverage,
        'last_submission_date': FieldValue.serverTimestamp(),
        'completed_surahs': updatedSurahs,
        'hafalan_ayat': (currentProgress?.hafalanAyat ?? 0) + hafalanAyatCount,
        'total_ayat_learned': (currentProgress?.totalAyatLearned ?? 0) + 1,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Check & award badges
      await checkAndAwardBadges(userId);
    } catch (e) {
      print('Error updating user progress: $e');
    }
  }

  /// Get global leaderboard (top 100)
  Future<List<StudentProgress>> getGlobalLeaderboard() async {
    try {
      final snapshot = await _db
          .collection('user_progress')
          .orderBy('average_score', descending: true)
          .orderBy('total_submissions', descending: true)
          .limit(100)
          .get();

      return snapshot.docs.map((doc) => StudentProgress.fromJson(doc.data())).toList();
    } catch (e) {
      print('Error fetching leaderboard: $e');
      return [];
    }
  }

  /// Get class leaderboard
  Future<List<StudentProgress>> getClassLeaderboard(String classId) async {
    try {
      final classRef = _db.collection('classes').doc(classId);
      final studentsSnapshot = await classRef.collection('students').get();

      final progressList = <StudentProgress>[];
      for (final studentDoc in studentsSnapshot.docs) {
        final studentId = studentDoc.id;
        final progress = await getUserProgress(studentId);
        if (progress != null) {
          progressList.add(progress);
        }
      }

      // Sort by average score
      progressList.sort((a, b) => b.averageScore.compareTo(a.averageScore));
      return progressList;
    } catch (e) {
      print('Error fetching class leaderboard: $e');
      return [];
    }
  }
}
