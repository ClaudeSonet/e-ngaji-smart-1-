import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import 'submission_results_screen.dart';

class RecordSubmissionScreen extends StatefulWidget {
  const RecordSubmissionScreen({super.key});

  @override
  State<RecordSubmissionScreen> createState() => _RecordSubmissionScreenState();
}

class _RecordSubmissionScreenState extends State<RecordSubmissionScreen> {
  bool _recording = false;

  final _fs = FirestoreService();
  final _storage = StorageService();
  // record 6.x uses AudioRecorder instead of Record
  final _recorder = AudioRecorder();

  // ignore: use_build_context_synchronously
  Future<void> _startRecording() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Microphone permission is required')));
      return;
    }

    final tmpDir = await getTemporaryDirectory();
    final filePath = '${tmpDir.path}/recitation_${DateTime.now().millisecondsSinceEpoch}.m4a';

    try {
      setState(() {
        _recording = true;
      });
      // use default RecordConfig (aacLc) from latest package
      await _recorder.start(const RecordConfig(), path: filePath);
    } catch (e) {
      setState(() => _recording = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to start recording')));
    }
  }

  // ignore: use_build_context_synchronously
  Future<void> _stopAndUpload() async {
    try {
      final path = await _recorder.stop();
      setState(() => _recording = false);
      if (path == null) return;

      final file = File(path);
      final storagePath = 'submissions/${DateTime.now().toIso8601String()}_${file.uri.pathSegments.last}';

      // Upload file
      final url = await _storage.uploadFile(file, storagePath);

      // Create submission record
      final docRef = await _fs.createSubmission({
        'userId': 'demoUser',
        'lessonId': 'demoLesson',
        'audioUrl': url,
        'duration': await _getAudioDurationSeconds(file),
      });
      if (!mounted) return;
      // ignore: unused_local_variable
      final _ = docRef.id; // keep for navigation below
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Submission uploaded (demo)')));

      // Navigate to results screen
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SubmissionResultsScreen(submissionId: docRef.id),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  Future<double> _getAudioDurationSeconds(File file) async {
    try {
      final player = AudioPlayer();
      await player.setFilePath(file.path);
      final dur = player.duration ?? Duration.zero;
      await player.dispose();
      return dur.inMilliseconds / 1000.0;
    } catch (e) {
      return 0.0;
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setoran Hafalan')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Rekam bacaan Anda lalu kirim untuk dinilai', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(_recording ? Icons.stop : Icons.mic),
              label: Text(_recording ? 'Stop & Upload' : 'Mulai Rekam'),
              onPressed: () async {
                if (_recording) {
                  await _stopAndUpload();
                } else {
                  await _startRecording();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
