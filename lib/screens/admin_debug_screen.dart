import 'package:flutter/material.dart';
import '../services/quran_data_service.dart';
import '../services/quran_complete_service.dart';
import '../services/firebase_auth_service.dart';

class AdminDebugScreen extends StatefulWidget {
  const AdminDebugScreen({super.key});

  @override
  State<AdminDebugScreen> createState() => _AdminDebugScreenState();
}

class _AdminDebugScreenState extends State<AdminDebugScreen> {
  final _quranService = QuranDataService();
  final _quranCompleteService = QuranCompleteService();
  final _authService = FirebaseAuthService();
  bool _loading = false;
  String _statusMessage = '';

  void _showMessage(String msg) {
    if (!mounted) return;
    setState(() => _statusMessage = msg);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _seedQuranData() async {
    setState(() => _loading = true);
    try {
      final exists = await _quranService.isSeedDataPresent();
      if (exists) {
        // ignore: use_build_context_synchronously
        if (mounted) _showMessage('Data seed sudah ada di Firestore');
        setState(() => _loading = false);
        return;
      }

      await _quranService.seedSampleQuran();
      // ignore: use_build_context_synchronously
      if (mounted) _showMessage('Quran data seed berhasil dibuat!');
    } catch (e) {
      // ignore: use_build_context_synchronously
      _showMessage('Error saat seed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _testSearch() async {
    setState(() => _loading = true);
    try {
      final results = await _quranService.searchAyat('الحمد');
      // ignore: use_build_context_synchronously
      if (mounted) _showMessage('Search results: ${results.length} ayat ditemukan');
    } catch (e) {
      // ignore: use_build_context_synchronously
      _showMessage('Error saat search: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _testGetJuz() async {
    setState(() => _loading = true);
    try {
      final ayat = await _quranService.getJuzAyat(1);
      // ignore: use_build_context_synchronously
      if (mounted) _showMessage('Juz 1: ${ayat.length} ayat ditemukan');
    } catch (e) {
      // ignore: use_build_context_synchronously
      _showMessage('Error saat fetch juz: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _seedCompleteQuran() async {
    setState(() => _loading = true);
    try {
      final isSeeded = await _quranCompleteService.isQuranSeeded();
      if (isSeeded) {
        // ignore: use_build_context_synchronously
        if (mounted) _showMessage('✓ Complete Quran sudah di-seed');
        setState(() => _loading = false);
        return;
      }

      // ignore: use_build_context_synchronously
      if (mounted) _showMessage('🔄 Mulai seeding 30 juz... ini mungkin butuh 2-5 menit...');

      await _quranCompleteService.seedCompleteQuran();
      // ignore: use_build_context_synchronously
      if (mounted) _showMessage('✓ 30 juz selesai di-seed! Quran lengkap siap digunakan.');
    } catch (e) {
      // ignore: use_build_context_synchronously
      _showMessage('✗ Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _signOut() async {
    await _authService.signOut();
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin & Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text('Quran Data Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Seed Quran Data (Juz 1-2)'),
              onPressed: _loading ? null : _seedQuranData,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.search),
              label: const Text('Test Search'),
              onPressed: _loading ? null : _testSearch,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.info),
              label: const Text('Fetch Juz 1'),
              onPressed: _loading ? null : _testGetJuz,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.library_books),
              label: const Text('🚀 Seed Complete Quran (30 Juz)'),
              onPressed: _loading ? null : _seedCompleteQuran,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_statusMessage, style: const TextStyle(fontSize: 14)),
              ),
            const SizedBox(height: 20),
            const Text('Auth Debug', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _signOut,
              child: const Text('Sign Out'),
            ),
            const SizedBox(height: 20),
            const Text('Notes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              '• Seed data is sample Juz 1-2 untuk testing.\n'
              '• Full 30 juz dapat dimuat dari JSON eksternal.\n'
              '• Seeding hanya dilakukan sekali per environment.\n'
              '• Monitor Firestore Console untuk verify data.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
