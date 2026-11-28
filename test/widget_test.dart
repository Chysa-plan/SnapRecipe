import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:snaprecipe/core/widgets/recipe_card.dart';
import 'package:snaprecipe/main.dart';
import 'package:snaprecipe/models/recipe.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Menampilkan panduan konfigurasi saat dart-define belum diisi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SnapRecipeApp());
    await tester.pumpAndSettle();

    expect(find.text('Konfigurasi Supabase Diperlukan'), findsOneWidget);
    expect(
      find.textContaining('--dart-define-from-file=dart_defines.json'),
      findsOneWidget,
    );
  });

  testWidgets('RecipeCard menampilkan badge Siap Masak, Hemat Kos & bookmark', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    var bookmarked = false;

    const sampleRecipe = RecipeMatch(
      id: 'rec-1',
      title: 'Telur Dadar Krispi Anak Kos',
      description: 'Menu penyelamat akhir bulan.',
      imageUrl: null,
      cookTimeMinutes: 10,
      servings: 1,
      difficulty: 'mudah',
      totalMain: 2,
      matchedMain: 2,
      missingMain: 0,
      matchedOptional: 0,
      matchPercentage: 100,
    );

    await tester.pumpWidget(
      SnapRecipeApp(
        homeOverride: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: RecipeCard(
              recipe: sampleRecipe,
              isBookmarked: false,
              onTap: () => tapped = true,
              onToggleBookmark: () => bookmarked = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Telur Dadar Krispi Anak Kos'), findsOneWidget);
    expect(find.text('Siap Masak 100%'), findsOneWidget);
    expect(find.text('Hemat Kos'), findsOneWidget);
    expect(find.text('10 menit'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
    await tester.pump();
    expect(bookmarked, isTrue);

    await tester.tap(find.text('Telur Dadar Krispi Anak Kos'));
    await tester.pump();
    expect(tapped, isTrue);
  });
}
