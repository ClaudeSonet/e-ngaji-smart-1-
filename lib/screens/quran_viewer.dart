import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../services/quran_data_service.dart';

class QuranViewerScreen extends StatefulWidget {
  const QuranViewerScreen({super.key});

  @override
  State<QuranViewerScreen> createState() => _QuranViewerScreenState();
}

class _QuranViewerScreenState extends State<QuranViewerScreen> {
  final _quranService = QuranDataService();
  final _searchController = TextEditingController();
  final _player = AudioPlayer();

  List<Map<String, dynamic>> _ayatList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAyat();
  }

  Future<void> _loadAyat() async {
    setState(() => _loading = true);
    final results = await _quranService.getJuzAyat(1);
    if (!mounted) return;
    setState(() {
      _ayatList = results;
      _loading = false;
    });
  }

  Future<void> _searchAyat(String keyword) async {
    if (keyword.trim().isEmpty) {
      await _loadAyat();
      return;
    }
    setState(() => _loading = true);
    final results = await _quranService.searchAyat(keyword);
    if (!mounted) return;
    setState(() {
      _ayatList = results;
      _loading = false;
    });
  }

  // ignore: use_build_context_synchronously
  Future<void> _playAudio(List<dynamic>? urls) async {
    if (urls == null || urls.isEmpty) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audio tidak tersedia')));
      return;
    }
    final url = urls.first.toString();
    try {
      await _player.setUrl(url);
      _player.play();
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memutar audio: $e')));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Al‑Qur\'an — e‑Ngaji Smart'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari ayat...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _searchAyat('');
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _searchAyat,
            ),
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'record',
            icon: const Icon(Icons.mic),
            label: const Text('Setoran'),
            onPressed: () => Navigator.pushNamed(context, '/record'),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.extended(
            heroTag: 'teacher',
            icon: const Icon(Icons.dashboard),
            label: const Text('Guru'),
            onPressed: () => Navigator.pushNamed(context, '/teacher'),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'admin',
            mini: true,
            onPressed: () => Navigator.pushNamed(context, '/admin'),
            child: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ayatList.isEmpty
              ? const Center(child: Text('Tidak ada ayat ditemukan'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _ayatList.length,
                  itemBuilder: (context, index) {
                    final ayah = _ayatList[index];
                    final arabic = ayah['arabicText'] ?? '';
                    final surah = ayah['surah'] ?? '';
                    final number = ayah['ayatNumber']?.toString() ?? '';
                    final translation = ayah['translation']?['id'] ?? '';
                    return Card(
                      child: ListTile(
                        title: Text('$surah $number', style: const TextStyle(fontSize: 18, fontFamily: 'Scheherazade')),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(arabic, style: const TextStyle(fontSize: 20)),
                            const SizedBox(height: 4),
                            Text(translation, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.play_arrow),
                          onPressed: () => _playAudio(ayah['audioUrls']),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
