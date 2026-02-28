import 'package:cloud_firestore/cloud_firestore.dart';

class QuranDataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Create sample Quran data structure for MV testing.
  /// In production, load from comprehensive JSON file with full 30 juz.
  Future<void> seedSampleQuran() async {
    final batch = _db.batch();

    // Sample data: Juz 1, selected ayat from various surahs
    final sampleData = {
      'juz_1': [
        {
          'surah': 'Al-Fatiha',
          'ayatNumber': 1,
          'arabicText': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          'transliteration': 'Bismillahir rahmanir rahim',
          'translation': {
            'id': 'Dengan menyebut nama Allah yang Maha Pengasih lagi Maha Penyayang',
            'en': 'In the name of Allah, the Most Merciful, the Most Compassionate',
            'ar': 'بسم الله الرحمن الرحيم'
          },
          'tafsir': {
            'kemenag': 'Ayat pembuka Al-Qur\'an yang dibaca sebelum membaca ayat-ayat berikutnya...',
            'ibn_katsir': 'Ini adalah tafsir Ibnu Katsir mengenai Basmalah...'
          },
          'audioUrls': [
            'https://www.learningcontainer.com/wp-content/uploads/2020/02/Kalimba.mp3'
          ],
        },
        {
          'surah': 'Al-Fatiha',
          'ayatNumber': 2,
          'arabicText': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          'transliteration': 'Alhamdulillahi rabbil alamin',
          'translation': {
            'id': 'Segala puji bagi Allah, Tuhan semesta alam',
            'en': 'All praise is due to Allah, Lord of the worlds',
            'ar': 'الحمد لله رب العالمين'
          },
          'tafsir': {
            'kemenag': 'Ayat kedua Al-Fatiha berbicara tentang pujian kepada Allah...',
            'ibn_katsir': 'Ibnu Katsir menjelaskan makna Al-Hamdu (segala pujian)...'
          },
          'audioUrls': [
            'https://www.learningcontainer.com/wp-content/uploads/2020/02/Kalimba.mp3',
          ],
        },
      ],
      'juz_2': [
        {
          'surah': 'Al-Baqarah',
          'ayatNumber': 40,
          'arabicText': 'يَا بَنِي إِسْرَائِيلَ اذْكُرُوا نِعْمَتِيَ الَّتِي أَنْعَمْتُ عَلَيْكُمْ',
          'transliteration': 'Ya bani isra\'ila zakriw ni\'mati allati an\'amtu alaikum',
          'translation': {
            'id': 'Wahai Bani Israel! Ingatlah nikmat-Ku yang telah Aku berikan kepada kalian',
            'en': 'O Children of Israel! Remember My favor which I have bestowed upon you',
            'ar': 'يا بني إسرائيل اذكروا نعمتي التي أنعمت عليكم'
          },
          'tafsir': {
            'kemenag': 'Ayat ini memulai komunikasi Allah dengan Bani Israel...',
            'ibn_katsir': 'Penjelasan tentang konteks Bani Israel dan ajaran mereka...'
          },
          'audioUrls': [],
        },
      ],
    };

    // Iterate through juz and create documents
    for (final entry in sampleData.entries) {
      final juzId = entry.key;
      final ayat = entry.value as List<dynamic>;

      for (final ayahData in ayat) {
        final docRef = _db.collection('quran').doc(juzId).collection('ayat').add(ayahData);
        batch.set(docRef as DocumentReference, ayahData);
      }
    }

    // Commit batch
    await batch.commit();
  }

  /// Fetch all ayat in a specific Juz
  Future<List<Map<String, dynamic>>> getJuzAyat(int juzNumber) async {
    final snap = await _db
        .collection('quran')
        .doc('juz_$juzNumber')
        .collection('ayat')
        .orderBy('ayatNumber')
        .get();

    return snap.docs.map((doc) => doc.data()).toList();
  }

  /// Search ayat by keyword (simple text search in Arabic/translation)
  Future<List<Map<String, dynamic>>> searchAyat(String keyword) async {
    final snap = await _db.collectionGroup('ayat').limit(50).get();

    final results = snap.docs
        .where((doc) {
          final data = doc.data();
          final arabic = data['arabicText']?.toString() ?? '';
          final trans = data['translation']?['id']?.toString() ?? '';
          return arabic.contains(keyword) || trans.toLowerCase().contains(keyword.toLowerCase());
        })
        .map((doc) => doc.data())
        .toList();

    return results;
  }

  /// Check if seed data already exists
  Future<bool> isSeedDataPresent() async {
    final snap = await _db.collection('quran').doc('juz_1').collection('ayat').limit(1).get();
    return snap.docs.isNotEmpty;
  }
}
