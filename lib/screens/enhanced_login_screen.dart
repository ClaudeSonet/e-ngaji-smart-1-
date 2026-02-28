import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_auth_service.dart';
import '../services/biometric_service.dart';

class EnhancedLoginScreen extends StatefulWidget {
  const EnhancedLoginScreen({super.key});

  @override
  State<EnhancedLoginScreen> createState() => _EnhancedLoginScreenState();
}

class _EnhancedLoginScreenState extends State<EnhancedLoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _authService = FirebaseAuthService();
  final _biometricService = BiometricService();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  bool _loading = false;
  bool _canBiometric = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _checkBiometric();
  }

  void _checkBiometric() async {
    final canBio = await _biometricService.canAuthenticate();
    setState(() => _canBiometric = canBio);
  }

  void _showErrorSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _navigateToHome() {
    Navigator.pushReplacementNamed(context, '/quran');
  }

  // Email login
  void _emailLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showErrorSnack('Email dan password tidak boleh kosong');
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await _authService.signInWithEmail(_emailController.text, _passwordController.text);
      _checkParentalConsent(cred.user!);
    } catch (e) {
      _showErrorSnack('Email login failed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Google login
  void _googleLogin() async {
    setState(() => _loading = true);
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred != null) {
        _checkParentalConsent(cred.user!);
      } else {
        _showErrorSnack('Google sign-in cancelled');
      }
    } catch (e) {
      _showErrorSnack('Google sign-in failed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Apple login
  void _appleLogin() async {
    setState(() => _loading = true);
    try {
      final cred = await _authService.signInWithApple();
      if (cred != null) {
        _checkParentalConsent(cred.user!);
      } else {
        _showErrorSnack('Apple sign-in cancelled');
      }
    } catch (e) {
      _showErrorSnack('Apple sign-in failed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Send OTP
  void _sendOTP() async {
    if (_phoneController.text.isEmpty) {
      _showErrorSnack('Nomor HP tidak boleh kosong');
      return;
    }
    setState(() => _loading = true);
    try {
      final verId = await _authService.sendOTP(_phoneController.text);
      setState(() => _verificationId = verId);
      _showErrorSnack('OTP dikirim ke nomor HP Anda');
    } catch (e) {
      _showErrorSnack('Gagal mengirim OTP: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Verify OTP
  void _verifyOTP() async {
    if (_verificationId == null || _otpController.text.isEmpty) {
      _showErrorSnack('OTP tidak boleh kosong');
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await _authService.verifyOTP(_verificationId!, _otpController.text);
      _checkParentalConsent(cred.user!);
    } catch (e) {
      _showErrorSnack('OTP verification failed: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Biometric login
  void _biometricLogin() async {
    setState(() => _loading = true);
    try {
      final authorized = await _biometricService.authenticate();
      if (authorized) {
        // In production, retrieve stored user from secure storage and auto-login
        _showErrorSnack('Biometric auth successful (demo)');
        _navigateToHome();
      } else {
        _showErrorSnack('Biometric authentication failed');
      }
    } catch (e) {
      _showErrorSnack('Biometric error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  // Check if parental consent is needed
  void _checkParentalConsent(User user) async {
    // Simple check: if under 18 (can be stored in custom claims), ask for consent
    // For demo, skip this and navigate directly
    _navigateToHome();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('e-Ngaji Smart — Masuk')),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.email), text: 'Email'),
              Tab(icon: Icon(Icons.login), text: 'Google'),
              Tab(icon: Icon(Icons.apple), text: 'Apple'),
              Tab(icon: Icon(Icons.phone), text: 'OTP'),
              Tab(icon: Icon(Icons.fingerprint), text: 'Biometric'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Email Tab
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(hintText: 'Email', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(hintText: 'Password', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loading ? null : _emailLogin,
                        child: Text(_loading ? 'Loading...' : 'Masuk dengan Email'),
                      ),
                    ],
                  ),
                ),
                // Google Tab
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Masuk dengan Google'),
                    onPressed: _loading ? null : _googleLogin,
                  ),
                ),
                // Apple Tab
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.apple),
                    label: const Text('Masuk dengan Apple'),
                    onPressed: _loading ? null : _appleLogin,
                  ),
                ),
                // OTP Tab
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(hintText: '+62812345678', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _loading || _verificationId != null ? null : _sendOTP,
                        child: const Text('Kirim OTP'),
                      ),
                      if (_verificationId != null) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '6-digit OTP', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loading ? null : _verifyOTP,
                          child: const Text('Verifikasi OTP'),
                        ),
                      ]
                    ],
                  ),
                ),
                // Biometric Tab
                Center(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Biometric Login'),
                    onPressed: (_loading || !_canBiometric) ? null : _biometricLogin,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
