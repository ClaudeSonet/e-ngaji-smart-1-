/// Student progress model
class StudentProgress {
  final String studentId;
  final String name;
  final int totalSubmissions;
  final double averageScore;
  final int totalAyatLearned;
  final List<String> completedSurahs;
  final DateTime? lastSubmissionDate;
  final int hafalanAyat; // jumlah ayat yang dihafalkan
  final int badges; // jumlah badges yang diperoleh

  StudentProgress({
    required this.studentId,
    required this.name,
    this.totalSubmissions = 0,
    this.averageScore = 0.0,
    this.totalAyatLearned = 0,
    this.completedSurahs = const [],
    this.lastSubmissionDate,
    this.hafalanAyat = 0,
    this.badges = 0,
  });

  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    return StudentProgress(
      studentId: json['student_id'] ?? '',
      name: json['name'] ?? '',
      totalSubmissions: json['total_submissions'] ?? 0,
      averageScore: (json['average_score'] as num?)?.toDouble() ?? 0.0,
      totalAyatLearned: json['total_ayat_learned'] ?? 0,
      completedSurahs: List<String>.from(json['completed_surahs'] ?? []),
      lastSubmissionDate: json['last_submission_date'] != null
          ? DateTime.parse(json['last_submission_date'])
          : null,
      hafalanAyat: json['hafalan_ayat'] ?? 0,
      badges: json['badges'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'name': name,
      'total_submissions': totalSubmissions,
      'average_score': averageScore,
      'total_ayat_learned': totalAyatLearned,
      'completed_surahs': completedSurahs,
      'last_submission_date': lastSubmissionDate?.toIso8601String(),
      'hafalan_ayat': hafalanAyat,
      'badges': badges,
    };
  }
}

/// Achievement Badge model
class AchievementBadge {
  final String id;
  final String name;
  final String description;
  final String icon;
  final int requirement; // e.g., 5 submissions = 5 for this badge

  AchievementBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.requirement,
  });

  factory AchievementBadge.fromJson(Map<String, dynamic> json) {
    return AchievementBadge(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '✨',
      requirement: json['requirement'] ?? 0,
    );
  }
}

/// Predefined badges
final kBadges = [
  AchievementBadge(
    id: 'first_submission',
    name: '🎙️ Pemula',
    description: 'Lakukan submission pertama',
    icon: '🎙️',
    requirement: 1,
  ),
  AchievementBadge(
    id: 'five_submissions',
    name: '📚 Pelajar Tekun',
    description: 'Lakukan 5 submission',
    icon: '📚',
    requirement: 5,
  ),
  AchievementBadge(
    id: 'twenty_submissions',
    name: '🌟 Dedikasi Tinggi',
    description: 'Lakukan 20 submission',
    icon: '🌟',
    requirement: 20,
  ),
  AchievementBadge(
    id: 'perfect_score',
    name: '💯 Sempurna',
    description: 'Raih skor 100',
    icon: '💯',
    requirement: 1,
  ),
  AchievementBadge(
    id: 'hafalan_5',
    name: '🏆 Hafal 5 Juz',
    description: 'Hafalkan 5 juz',
    icon: '🏆',
    requirement: 5,
  ),
  AchievementBadge(
    id: 'hafalan_10',
    name: '👑 Hafal 10 Juz',
    description: 'Hafalkan 10 juz',
    icon: '👑',
    requirement: 10,
  ),
];
