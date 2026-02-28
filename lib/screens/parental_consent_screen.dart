import 'package:flutter/material.dart';
import '../services/parental_consent_service.dart';

class ParentalConsentScreen extends StatefulWidget {
  final String childUserId;

  const ParentalConsentScreen({super.key, required this.childUserId});

  @override
  State<ParentalConsentScreen> createState() => _ParentalConsentScreenState();
}

class _ParentalConsentScreenState extends State<ParentalConsentScreen> {
  final _parentEmailController = TextEditingController();
  bool _submitting = false;
  final _consentService = ParentalConsentService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Persetujuan Orangtua')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Akun ini untuk pengguna di bawah 18 tahun.\nOranngtua/wali harus memberikan persetujuan.',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _parentEmailController,
              decoration: const InputDecoration(
                hintText: 'Email Orangtua/Wali',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _submitting
                  ? null
                  : () async {
                      setState(() => _submitting = true);
                      try {
                        await _consentService.recordConsent(
                          widget.childUserId,
                          _parentEmailController.text,
                          true,
                        );
                        if (!mounted) return;
                        // ignore: use_build_context_synchronously
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Persetujuan tercatat. Link verifikasi dikirim ke email orangtua.')),
                        );
                        Navigator.pop(context, true);
                      } catch (e) {
                        // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                      } finally {
                        setState(() => _submitting = false);
                      }
                    },
              child: const Text('Lanjutkan dengan Email Orangtua'),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _parentEmailController.dispose();
    super.dispose();
  }
}
