import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Complete Quran Data Service
/// Fetches from Al-Quran Cloud API & seeds to Firestore
/// Covers all 30 juz, 114 surahs, complete ayat
class QuranCompleteService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _apiBaseUrl = 'https://api.alquran.cloud/v1';

  /// Fetch complete Quran with translations from API & seed to Firestore
  /// Language: 'en', 'id', 'ar'
  Future<void> seedCompleteQuran({
    String translationEn = 'sahih',
    String translationId = 'id.indonesian',
  }) async {
    print('Starting complete Quran seeding...');

    try {
      // Check if already seeded
      final existing = await _db.collection('quran_complete').doc('metadata').get();
      if (existing.exists) {
        print('✓ Quran already seeded');
        return;
      }

      // Fetch Arabic Quran
      final arabicRes = await _fetchQuranWithTranslation('quran');
      if (arabicRes == null) throw Exception('Failed to fetch Arabic Quran');

      // Fetch English translation
      final enRes = await _fetchQuranWithTranslation('en.$translationEn');
      if (enRes == null) throw Exception('Failed to fetch English translation');

      // Fetch Indonesian translation
      final idRes = await _fetchQuranWithTranslation('id.$translationId');
      if (idRes == null) throw Exception('Failed to fetch Indonesian translation');

      // Merge & seed to Firestore
      await _mergeAndSeed(arabicRes, enRes, idRes);

      // Save metadata
      await _db.collection('quran_complete').doc('metadata').set({
        'seeded_at': FieldValue.serverTimestamp(),
        'total_surahs': 114,
        'total_juz': 30,
        'translations': {
          'en': translationEn,
          'id': translationId,
        }
      });

      print('✓ Complete Quran seeded successfully!');
    } catch (e) {
      print('✗ Error seeding Quran: $e');
      rethrow;
    }
  }

  /// Fetch Quran data from API
  Future<Map<String, dynamic>?> _fetchQuranWithTranslation(String edition) async {
    try {
      final res = await http.get(
        Uri.parse('$_apiBaseUrl/quran/$edition'),
      ).timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        return jsonDecode(res.body)['data'];
      } else {
        print('✗ API error: ${res.statusCode}');
        return null;
      }
    } catch (e) {
      print('✗ Network error: $e');
      return null;
    }
  }

  /// Merge translations & seed to Firestore with batching
  Future<void> _mergeAndSeed(
    Map<String, dynamic> arabic,
    Map<String, dynamic> english,
    Map<String, dynamic> indonesian,
  ) async {
    const batchSize = 50;
    var batch = _db.batch();
    var batchCount = 0;

    final surahs = (arabic['surahs'] as List<dynamic>?) ?? [];

    for (int i = 0; i < surahs.length; i++) {
      final surah = surahs[i] as Map<String, dynamic>;
      final surahNumber = surah['number'] as int;
      final surahName = surah['name'] ?? 'Surah $surahNumber';
      final juzList = surah['juz'] as List<dynamic>? ?? [];

      final ayahs = (surah['ayahs'] as List<dynamic>?) ?? [];

      for (int j = 0; j < ayahs.length; j++) {
        final ayah = ayahs[j] as Map<String, dynamic>;
        final ayahNumber = ayah['number'] as int;
        final ayahInSurah = ayah['numberInSurah'] as int;

        // Compose full ayat data
        final ayahDoc = {
          'surah_number': surahNumber,
          'surah_name': surahName,
          'ayah_number': ayahNumber,
          'ayah_in_surah': ayahInSurah,
          'juz': juzList.isNotEmpty ? (juzList.first as int?) ?? 1 : 1,
          'arabic_text': ayah['text'] ?? '',
          'transliteration': ayah['transliteration']?['en'] ?? '',
          'translations': {
            'ar': ayah['text'] ?? '',
            'en': english['surahs']?[i]?['ayahs']?[j]?['text'] ?? '',
            'id': indonesian['surahs']?[i]?['ayahs']?[j]?['text'] ?? '',
          },
          'audio_urls': [
            'https://cdn.islamic.network/quran/audio/128/${surahNumber}_$ayahInSurah.mp3'
          ],
          'created_at': FieldValue.serverTimestamp(),
        };

        // Ref: quran_complete/juz_{juz}/surahs/{surah}/ayahs/{ayah_num}
        final docRef = _db
            .collection('quran_complete')
            .doc('juz_${juzList.isNotEmpty ? juzList.first : 1}')
            .collection('surahs')
            .doc(surahNumber.toString())
            .collection('ayahs')
            .doc(ayahNumber.toString());

        batch.set(docRef, ayahDoc);
        batchCount++;

        // Commit batch every 50 docs
        if (batchCount >= batchSize) {
          await batch.commit();
          batch = _db.batch();
          batchCount = 0;
          print('✓ Seeded ${i + 1}/${surahs.length} surahs...');
        }
      }
    }

    // Final commit
    if (batchCount > 0) {
      await batch.commit();
    }
  }

  /// Get all surahs
  Future<List<Map<String, dynamic>>> getAllSurahs() async {
    try {
      final snapshot = await _db
          .collectionGroup('surahs')
          .orderBy('surah_number')
          .limit(114)
          .get();

      final surahs = <Map<String, dynamic>>[];
      for (final doc in snapshot.docs) {
        surahs.add(doc.data());
      }
      return surahs;
    } catch (e) {
      print('Error fetching surahs: $e');
      return [];
    }
  }

  /// Get surah by number
  Future<Map<String, dynamic>?> getSurah(int surahNumber) async {
    try {
      final snapshot = await _db
          .collectionGroup('surahs')
          .where('surah_number', isEqualTo: surahNumber)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return snapshot.docs.first.data();
    } catch (e) {
      print('Error fetching surah: $e');
      return null;
    }
  }

  /// Get all ayat for a surah
  Future<List<Map<String, dynamic>>> getAyahsForSurah(int surahNumber) async {
    try {
      final snapshot = await _db
          .collectionGroup('ayahs')
          .where('surah_number', isEqualTo: surahNumber)
          .orderBy('ayah_in_surah')
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error fetching ayahs: $e');
      return [];
    }
  }

  /// Get ayat by juz
  Future<List<Map<String, dynamic>>> getAyatByJuz(int juzNumber) async {
    try {
      final snapshot = await _db
          .collection('quran_complete')
          .doc('juz_$juzNumber')
          .collection('surahs')
          .orderBy('surah_number')
          .get();

      final result = <Map<String, dynamic>>[];
      for (final surahDoc in snapshot.docs) {
        final ayahsSnapshot = await surahDoc.reference
            .collection('ayahs')
            .orderBy('ayah_in_surah')
            .get();
        result.addAll(ayahsSnapshot.docs
            .map((doc) => doc.data()));
      }
      return result;
    } catch (e) {
      print('Error fetching juz ayahs: $e');
      return [];
    }
  }

  /// Search across all ayat
  Future<List<Map<String, dynamic>>> searchAyat(String keyword) async {
    try {
      // For now, use simple client-side search
      // (Firestore fulltext search needs extension)
      final snapshot = await _db.collectionGroup('ayahs').limit(500).get();

      final results = snapshot.docs
          .map((doc) => doc.data())
          .where((ayah) {
            final arabic = ayah['arabic_text']?.toString() ?? '';
            final enTrans = ayah['translations']?['en']?.toString() ?? '';
            final idTrans = ayah['translations']?['id']?.toString() ?? '';
            final kw = keyword.toLowerCase();

            return arabic.contains(keyword) ||
                enTrans.toLowerCase().contains(kw) ||
                idTrans.toLowerCase().contains(kw);
          })
          .take(100)
          .toList();

      return results;
    } catch (e) {
      print('Error searching: $e');
      return [];
    }
  }

  /// Check if Quran is seeded
  Future<bool> isQuranSeeded() async {
    try {
      final doc = await _db.collection('quran_complete').doc('metadata').get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}
