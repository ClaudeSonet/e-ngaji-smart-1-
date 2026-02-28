import 'package:flutter/material.dart';
import '../services/submission_results_service.dart';

class SubmissionResultsScreen extends StatefulWidget {
  final String submissionId;

  const SubmissionResultsScreen({super.key, required this.submissionId});

  @override
  State<SubmissionResultsScreen> createState() => _SubmissionResultsScreenState();
}

class _SubmissionResultsScreenState extends State<SubmissionResultsScreen> {
  final _resultsService = SubmissionResultsService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Setoran')),
      body: StreamBuilder<SubmissionResult>(
        stream: _resultsService.watchSubmissionResult(widget.submissionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final result = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Status indicator
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: ${result.status.toUpperCase()}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (result.status == 'processing')
                        const Row(
                          children: [
                            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                            SizedBox(width: 12),
                            Text('Sedang diproses...'),
                          ],
                        )
                      else if (result.status == 'completed')
                        const Text('Selesai ✓', style: TextStyle(color: Colors.green))
                      else if (result.status == 'failed')
                        const Text('Gagal ✗', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Score display
              if (result.score != null)
                Card(
                  color: _getScoreColor(result.score!),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text('${result.score}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 8),
                        Text(_getScoreLabel(result.score!), style: const TextStyle(fontSize: 18, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Errors section
              if (result.errors != null && result.errors!.isNotEmpty) ...[
                const Text('Kesalahan Ditemukan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...result.errors!.map((error) => Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${error['type']?.toString().toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                        const SizedBox(height: 4),
                        Text(error['message']?.toString() ?? 'Kesalahan tidak terdaftar'),
                        if (error['severity'] != null) ...[
                          const SizedBox(height: 4),
                          Text('Tingkat: ${error['severity']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ]
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 16),
              ],

              // Recommendations section
              if (result.recommendations != null && result.recommendations!.isNotEmpty) ...[
                const Text('Rekomendasi Perbaikan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...result.recommendations!.map((rec) => Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline, color: Colors.blue),
                        const SizedBox(width: 12),
                        Expanded(child: Text(rec)),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 16),
              ],

              // Completed at
              if (result.completedAt != null)
                Text('Diproses pada: ${result.completedAt?.toString() ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.grey)),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getScoreLabel(int score) {
    if (score >= 90) return 'Sempurna!';
    if (score >= 80) return 'Baik';
    if (score >= 60) return 'Cukup';
    return 'Perlu Perbaikan';
  }
}
