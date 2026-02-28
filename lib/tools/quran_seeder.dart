import 'package:cloud_firestore/cloud_firestore.dart';

/// Simple seeder to create a sample Juz 1 with a few ayat for testing.
Future<void> seedSampleQuran() async {
  final db = FirebaseFirestore.instance;
  final juzDoc = db.collection('quran').doc('juz_1');
  final ayatCol = juzDoc.collection('ayat');

  final sample = [
    {
      'number': 1,
      'arabicText': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      'translation': {'id': 'Dengan nama Allah, Yang Maha Pengasih, Maha Penyayang', 'en': 'In the name of Allah, the Most Merciful, the Most Compassionate'},
    },
    {
      'number': 2,
      'arabicText': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      'translation': {'id': 'Segala puji bagi Allah, Tuhan semesta alam', 'en': 'All praise is due to Allah, Lord of the worlds'},
    }
  ];

  for (final ayat in sample) {
    await ayatCol.add({...ayat, 'createdAt': FieldValue.serverTimestamp()});
  }
}
