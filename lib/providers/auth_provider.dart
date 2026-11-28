import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';

/// Mengelola state autentikasi dan profil pengguna.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;
  UserProfile? _profile;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserProfile? get profile => _profile;
  User? get currentUser => _authService.currentUser;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> loadProfile() async {
    try {
      _profile = await _authService.fetchProfile();
      notifyListeners();
    } catch (_) {
      // Profil fallback tidak boleh menghentikan sesi aktif.
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      await loadProfile();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal masuk. Periksa koneksi internet Anda dan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (response.session == null) {
        _errorMessage =
            'Akun berhasil dibuat. Silakan cek email Anda untuk konfirmasi sebelum masuk.';
        return false;
      }
      await loadProfile();
      return true;
    } on AuthException catch (e) {
      _errorMessage = _mapAuthError(e.message);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal mendaftar. Periksa koneksi internet Anda dan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signOut();
      _profile = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapAuthError(String raw) {
    final msg = raw.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Silakan cek kotak masuk email Anda.';
    }
    if (msg.contains('user already registered')) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }
    if (msg.contains('password')) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return raw;
  }
}
