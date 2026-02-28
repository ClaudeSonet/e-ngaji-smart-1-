import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Local Firebase Emulator Configuration
/// 
/// Run locally for testing without hitting production Firebase:
/// `firebase emulators:start`
class FirebaseEmulatorConfig {
  static Future<void> connectToEmulators() async {
    if (!kIsWeb) {
      // Connect to Auth Emulator
      try {
        await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
      } catch (e) {
        print('Auth emulator already connected or not available');
      }

      // Connect to Firestore Emulator
      try {
        FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
      } catch (e) {
        print('Firestore emulator already connected or not available');
      }
    }
  }

  /// Initialize Firestore for testing with sample data
  static Future<void> seedTestData() async {
    final db = FirebaseFirestore.instance;

    // Create sample submissions collection
    await db.collection('submissions').doc('test_submission_1').set({
      'userId': 'test_user_1',
      'lessonId': 'juz_1_ayat_1',
      'audioUrl': 'gs://test-bucket/audio/test_1.m4a',
      'status': 'completed',
      'createdAt': DateTime.now(),
      'result': {
        'score': 85,
        'transcript': 'بسم الله الرحمن الرحيم',
        'errors': [
          {'type': 'harakat', 'message': 'Fathah kurang jelas', 'severity': 'low'},
        ],
        'recommendations': ['Ulangi dengan fathah lebih jelas'],
        'completedAt': DateTime.now(),
      }
    });

    // Create sample user
    await db.collection('users').doc('test_user_1').set({
      'name': 'Test User',
      'email': 'test@example.com',
      'role': 'student',
      'language': 'id',
      'createdAt': DateTime.now(),
    });

    // Create sample quran data
    await db.collection('quran').doc('juz_1').collection('ayat').add({
      'surah': 'Al-Fatiha',
      'ayatNumber': 1,
      'arabicText': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'translation': {'id': 'Dengan menyebut nama Allah', 'en': 'In the name of Allah'},
      'audioUrls': ['https://example.com/audio/fatiha_1.mp3'],
    });

    print('✓ Test data seeded to Firebase Emulator');
  }
}

// Flag to detect web platform
const kIsWeb = false;
