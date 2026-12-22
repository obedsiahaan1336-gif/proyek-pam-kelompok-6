import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// Data sesi pengguna yang sudah dipetakan server (role berasal dari database).
class AuthSession {
  final int id;
  final String name;
  final String email;
  final String role; // admin | dokter | pasien

  const AuthSession({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AuthSession.fromJson(Map<String, dynamic> j) {
    final rawRole = j['role'];
    final role = rawRole is Map ? rawRole['code'] : rawRole;
    return AuthSession(
      id: int.parse(j['id'].toString()),
      name: (j['name'] ?? '').toString(),
      email: (j['email'] ?? '').toString(),
      role: (role ?? 'pasien').toString(),
    );
  }

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'email': email, 'role': role};
}

/// F01: login/registrasi Firebase Authentication (email/password atau Google
/// Sign-In), lalu Firebase ID Token dikirim ke REST API untuk diverifikasi
/// dan dipetakan ke user + role. Sesi Firebase tersimpan lokal oleh SDK;
/// ringkasan sesi disimpan di SharedPreferences agar bisa dibuka saat offline.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _kSession = 'auth_session';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _google = GoogleSignIn(scopes: ['email', 'profile']);

  AuthSession? current;

  Future<String?> idToken() async => _auth.currentUser?.getIdToken();

  Future<AuthSession> signInWithEmail(String email, String password) async {
    await _wrap(() => _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password));
    return _exchange();
  }

  Future<AuthSession> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final cred = await _wrap(() => _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password));
    try {
      await cred.user?.updateDisplayName(name);
      await cred.user?.sendEmailVerification();
    } catch (_) {
      // Tidak fatal: pendaftaran di server tetap dilanjutkan.
    }
    return _exchange(name: name, phone: phone);
  }

  /// Mengembalikan null bila pengguna membatalkan pilihan akun Google.
  Future<AuthSession?> signInWithGoogle() async {
    final account = await _google.signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    await _wrap(() => _auth.signInWithCredential(credential));
    return _exchange();
  }

  /// Dipanggil saat aplikasi dibuka. Null berarti harus login.
  Future<AuthSession?> restoreSession() async {
    if (_auth.currentUser == null) return null;
    final prefs = await SharedPreferences.getInstance();
    try {
      final me = await ApiClient().get('/auth/me') as Map<String, dynamic>;
      return _remember(AuthSession.fromJson(me));
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await signOut();
        return null;
      }
    } catch (_) {
      // Offline / server mati: pakai ringkasan sesi terakhir.
    }
    final cached = prefs.getString(_kSession);
    if (cached == null) return null;
    return _remember(
        AuthSession.fromJson(jsonDecode(cached) as Map<String, dynamic>),
        persist: false);
  }

  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {}
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSession);
    current = null;
    ApiClient.currentUserId = '';
    ApiClient.currentUserRole = 'pasien';
    ApiClient.currentUserEmail = null;
  }

  Future<AuthSession> _exchange({String? name, String? phone}) async {
    final data = await ApiClient().post('/auth/firebase', {
      if (name != null) 'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    }) as Map<String, dynamic>;
    return _remember(AuthSession.fromJson(data));
  }

  Future<AuthSession> _remember(AuthSession s, {bool persist = true}) async {
    current = s;
    ApiClient.currentUserId = s.id.toString();
    ApiClient.currentUserRole = s.role;
    ApiClient.currentUserEmail = s.email;
    if (persist) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kSession, jsonEncode(s.toJson()));
    }
    return s;
  }

  /// Menerjemahkan error Firebase ke pesan yang bisa dibaca pengguna.
  Future<T> _wrap<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw ApiException(_message(e.code));
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'user-disabled':
        return 'Akun dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }
}