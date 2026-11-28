import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';

/// Layanan autentikasi dan profil pengguna berbasis Supabase Auth.
class AuthService {
  AuthService(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{'full_name': fullName.trim()},
    );
  }

  Future<void> signOut() {
    return _client.auth.signOut();
  }

  Future<UserProfile?> fetchProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select('id, full_name, email')
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) {
      return UserProfile(
        id: user.id,
        fullName:
            (user.userMetadata?['full_name'] as String?) ?? 'Pengguna SnapRecipe',
        email: user.email ?? '',
      );
    }

    return UserProfile.fromJson(data);
  }
}
