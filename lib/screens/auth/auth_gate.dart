import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/saved_provider.dart';
import '../main_shell.dart';
import 'config_missing_screen.dart';
import 'login_screen.dart';

/// Gerbang utama yang mengarahkan pengguna berdasarkan status sesi Supabase.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<AuthState>? _authSub;
  Session? _session;
  String? _loadedForUserId;

  @override
  void initState() {
    super.initState();
    if (!SupabaseConfig.isConfigured) return;

    final auth = Supabase.instance.client.auth;
    _session = auth.currentSession;

    if (_session != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _bootstrapUserData(_session!.user.id);
      });
    }

    _authSub = auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      final newSession = data.session;
      setState(() {
        _session = newSession;
      });

      if (newSession != null) {
        _bootstrapUserData(newSession.user.id);
      } else {
        _clearUserData();
      }
    });
  }

  Future<void> _bootstrapUserData(String userId) async {
    if (_loadedForUserId == userId) return;
    _loadedForUserId = userId;

    final authProvider = context.read<AuthProvider>();
    final pantryProvider = context.read<PantryProvider>();
    final recipeProvider = context.read<RecipeProvider>();
    final savedProvider = context.read<SavedProvider>();

    await Future.wait<void>(<Future<void>>[
      authProvider.loadProfile(),
      pantryProvider.loadPantry(),
      recipeProvider.loadRecommendations(),
    ]);

    if (!mounted) return;
    await savedProvider.loadSavedData(pantryProvider.selectedIds);
  }

  void _clearUserData() {
    _loadedForUserId = null;
    context.read<PantryProvider>().clearSessionState();
    context.read<RecipeProvider>().clearSessionState();
    context.read<SavedProvider>().clearSessionState();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.isConfigured) {
      return const ConfigMissingScreen();
    }

    if (_session == null) {
      return const LoginScreen();
    }

    return const MainShell();
  }
}
