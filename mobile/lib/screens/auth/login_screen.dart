import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../services/api_client.dart';
import '../admin/admin_dashboard_screen.dart';
import '../doctor/doctor_home_screen.dart';
import '../home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final ApiClient _apiClient = ApiClient();
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController(text: 'pasien1@dummy.example.com');
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  final Map<String, String> _demoEmails = {
    'pasien1@dummy.example.com': 'Pasien Dummy Satu (Pasien)',
    'pasien2@dummy.example.com': 'Pasien Dummy Dua (Pasien)',
    'andini@dummy.example.com': 'dr. Andini Dummy (Dokter)',
    'admin@dummy.example.com': 'Admin Dummy (Admin)',
  };

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final inputEmail = _emailController.text.trim().toLowerCase();

      final loginRes = await _apiClient.post('/auth/login', {
        'email': inputEmail,
      });

      if (!mounted) return;

      final serverRole = loginRes['role'] ?? 'pasien';
      final userId = loginRes['id'].toString();

      ApiClient.currentUserId = userId;
      ApiClient.currentUserRole = serverRole;
      ApiClient.currentUserEmail = inputEmail;

      if (serverRole == 'admin') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen()),
        );
      } else if (serverRole == 'dokter') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DoctorHomeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }

      final String email = googleUser.email;
      final String name = googleUser.displayName ?? email.split('@').first;
      final String googleId = googleUser.id;

      final res = await _apiClient.post('/auth/google-login', {
        'email': email,
        'name': name,
        'google_id': googleId,
      });

      if (!mounted) return;

      final userId = res['id'].toString();
      final role = res['role'] ?? 'pasien';

      ApiClient.currentUserId = userId;
      ApiClient.currentUserRole = role;
      ApiClient.currentUserEmail = email;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Autentikasi Google Berhasil! Masuk sebagai $email'),
          backgroundColor: Colors.green,
        ),
      );

      if (role == 'admin') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen()),
        );
      } else if (role == 'dokter') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DoctorHomeScreen()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login Google via SDK: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF8),
      appBar: AppBar(
        title: const Text('Masuk Ke Akun'),
        backgroundColor: const Color(0xFFF6FAF8),
        foregroundColor: const Color(0xFF181D1B),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.local_hospital,
                        size: 56, color: Color(0xFF005E53)),
                    const SizedBox(height: 8),
                    const Text(
                      'RS Aman dan Damai',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF005E53),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Silakan masuk dengan alamat email terdaftar',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(color: Colors.red, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Quick Demo Email Selector
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pilih Contoh Email Terdaftar (Opsional):',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _emailController.text,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              border: OutlineInputBorder(),
                              fillColor: Colors.white,
                              filled: true,
                            ),
                            items: _demoEmails.entries.map((e) {
                              return DropdownMenuItem<String>(
                                value: e.key,
                                child: Text(
                                  '${e.value} (${e.key})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _emailController.text = val;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Email Terdaftar (Wajib)',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!v.contains('@')) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Kata Sandi',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF005E53),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text('Masuk Ke Akun', style: TextStyle(fontSize: 15)),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.g_mobiledata, color: Colors.red, size: 28),
                      label: const Text('Masuk dengan Akun Google', style: TextStyle(color: Colors.black87)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: _isLoading ? null : _handleGoogleLogin,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (context) => const RegisterScreen()),
                        );
                      },
                      child: const Text(
                        'Belum punya akun? Daftar Pasien Baru',
                        style: TextStyle(color: Color(0xFF005E53)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
