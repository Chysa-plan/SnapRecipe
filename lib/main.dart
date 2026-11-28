import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/pantry_provider.dart';
import 'providers/recipe_provider.dart';
import 'providers/saved_provider.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/config_missing_screen.dart';
import 'services/auth_service.dart';
import 'services/pantry_service.dart';
import 'services/recipe_service.dart';
import 'services/saved_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
  }

  runApp(const SnapRecipeApp());
}

/// Root widget aplikasi SnapRecipe.
class SnapRecipeApp extends StatelessWidget {
  const SnapRecipeApp({super.key, this.homeOverride});

  final Widget? homeOverride;

  @override
  Widget build(BuildContext context) {
    if (homeOverride != null) {
      return MaterialApp(
        title: 'SnapRecipe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: homeOverride,
      );
    }

    if (!SupabaseConfig.isConfigured) {
      return MaterialApp(
        title: 'SnapRecipe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const ConfigMissingScreen(),
      );
    }

    final client = Supabase.instance.client;

    return MultiProvider(
      providers: <ChangeNotifierProvider<dynamic>>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(AuthService(client)),
        ),
        ChangeNotifierProvider<PantryProvider>(
          create: (_) => PantryProvider(PantryService(client)),
        ),
        ChangeNotifierProvider<RecipeProvider>(
          create: (_) => RecipeProvider(RecipeService(client)),
        ),
        ChangeNotifierProvider<SavedProvider>(
          create: (_) => SavedProvider(SavedService(client)),
        ),
      ],
      child: MaterialApp(
        title: 'SnapRecipe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
