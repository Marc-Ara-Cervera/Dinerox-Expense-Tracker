import 'package:flutter/material.dart';
import 'package:dinerox/app/providers.dart';
import 'package:dinerox/data/database/database.dart';
import 'package:dinerox/main.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppDatabase> _createTestDb() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  await db.ensureSettings();
  return db;
}

void main() {
  testWidgets('Shows onboarding when not completed', (tester) async {
    final db = await _createTestDb();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          backgroundServicesEnabledProvider.overrideWithValue(false),
        ],
        child: const DineroxApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(); // Clear the splash screen after animate exit completes

    // Verify we start at ORestoreScreen
    expect(find.text('¿Tienes una copia de seguridad?'), findsOneWidget);
    expect(find.text('Empezar de cero'), findsOneWidget);

    // Force transition to T1HookScreen by jumping page directly on PageView controller
    final PageView pageView = tester.widget(find.byType(PageView));
    pageView.controller!.jumpToPage(1);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // Verify we are at T1HookScreen
    expect(find.text('¿Sabes exactamente en qué gastas tu dinero cada mes?'), findsOneWidget);
    expect(find.text('Descubre cómo →'), findsOneWidget);
  });

  testWidgets('Shows dashboard when onboarding completed', (tester) async {
    final db = await _createTestDb();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          onboardingCompletedProvider.overrideWith((ref) => true),
          backgroundServicesEnabledProvider.overrideWithValue(false),
        ],
        child: const DineroxApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Inicio'), findsNWidgets(2));
  });
}
