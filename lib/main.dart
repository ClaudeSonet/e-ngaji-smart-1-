import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/enhanced_login_screen.dart';
import 'screens/quran_viewer.dart';
import 'screens/parental_consent_screen.dart';
import 'screens/record_submission.dart';
import 'screens/teacher_dashboard.dart';
import 'screens/admin_debug_screen.dart';
import 'screens/leaderboard_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
  runApp(const ENgajiSmartApp());
}

class ENgajiSmartApp extends StatelessWidget {
  const ENgajiSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF046A4B); // emerald
    // final gold = const Color(0xFFD4AF37); // unused

    return MaterialApp(
      title: 'e-Ngaji Smart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        primaryColor: primary,
        useMaterial3: true,
        appBarTheme: AppBarTheme(backgroundColor: primary, foregroundColor: Colors.white),
      ),
      darkTheme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: Brightness.dark),
      ),
      routes: {
        '/': (context) => const EnhancedLoginScreen(),
        '/quran': (context) => const QuranViewerScreen(),
        '/record': (context) => const RecordSubmissionScreen(),
        '/teacher': (context) => const TeacherDashboardScreen(),
        '/consent': (context) => ParentalConsentScreen(childUserId: 'demo'),
        '/admin': (context) => const AdminDebugScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
      },
      initialRoute: '/',
    );
  }
}
