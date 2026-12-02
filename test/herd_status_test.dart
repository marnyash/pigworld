import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:proj/features/auth/domain/entities/farm.dart';
import 'package:proj/features/auth/domain/entities/session.dart';
import 'package:proj/features/auth/domain/entities/user.dart';
import 'package:proj/features/auth/presentation/providers/auth_provider.dart';
import 'package:proj/features/herd/data/herd_api.dart';
import 'package:proj/features/herd/domain/entities/animal.dart';
import 'package:proj/features/herd/domain/pig_profile_action.dart';
import 'package:proj/features/herd/presentation/pages/herd_page.dart';
import 'package:proj/features/herd/presentation/pages/pig_profile_details_page.dart';
import 'package:proj/features/herd/presentation/providers/herd_provider.dart';
import 'package:proj/features/health/domain/entities/health_record.dart';
import 'package:proj/features/health/presentation/providers/health_providers.dart';
import 'package:proj/features/breeding/domain/entities/pregnancy.dart';
import 'package:proj/features/breeding/presentation/providers/pregnancy_provider.dart';
import 'package:proj/l10n/generated/app_localizations.dart';
import 'package:proj/security/authorization/roles.dart';

void main() {
  testWidgets('pig profile page shows photo fallback and key profile fields', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          healthRecordsProvider.overrideWith(_TestHealthRecordsNotifier.new),
          pregnancyProvider.overrideWith(_TestPregnancyNotifier.new),
        ],
        child: MaterialApp(
          home: PigProfileDetailsPage(
            animal: Animal(
              id: 'pig-1',
              tag: 'TAG-1',
              name: 'Sow One',
              type: 'sow',
              sex: 'female',
              status: 'active',
              weightKg: 92.5,
              isPregnant: true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sow One'), findsNWidgets(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Age'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('92.5 kg'), findsOneWidget);
    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Pregnant'), findsWidgets);
    expect(find.byIcon(Icons.pets_outlined), findsOneWidget);
  });

  testWidgets('entering and saving pig details does not use disposed inputs', (
    WidgetTester tester,
  ) async {
    final api = _FakeHerdApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_TestAuthNotifier.new),
          herdApiProvider.overrideWithValue(api),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HerdPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Pig'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'PIG-NEW');
    await tester.enterText(fields.at(1), '45.5');
    await tester.tap(find.text('Add pig').last);
    await tester.pumpAndSettle();

    expect(api.createdTags, ['PIG-NEW']);
    expect(tester.takeException(), isNull);
  });

  test('health status choices include insemination and hoof cutting', () {
    final labels = pigProfileActionsForSex(
      'female',
    ).map((action) => action.label).toList();

    expect(labels, contains('Insemination'));
    expect(labels, contains('Hoof Cutting'));
    expect(labels, contains('Treated'));
    expect(labels, contains('Deworming'));
  });

  testWidgets('herd page does not show the herd status summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HerdPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Herd status'), findsNothing);
    expect(find.text('Pregnant'), findsNothing);
    expect(find.text('Vaccinated'), findsNothing);
    expect(find.text('Registered herd'), findsNothing);
    expect(find.text('Details entered'), findsNothing);
    expect(find.text('Your animals'), findsNothing);
    expect(find.textContaining('Setup saved:'), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });
}

class _TestAuthNotifier extends AuthNotifier {
  @override
  AsyncValue<Session?> build() => const AsyncData(
    Session(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: User(
        id: 'user-1',
        name: 'Test User',
        email: 'test@example.com',
        role: UserRole.farmOwner,
      ),
      farms: [Farm(id: 'farm-1', name: 'Test Farm')],
      selectedFarm: Farm(id: 'farm-1', name: 'Test Farm'),
    ),
  );
}

class _TestHealthRecordsNotifier extends HealthRecordsNotifier {
  @override
  Future<List<HealthRecord>> build() async => [];
}

class _TestPregnancyNotifier extends PregnancyNotifier {
  @override
  Future<List<Pregnancy>> build() async => [];
}

class _FakeHerdApi extends HerdApi {
  _FakeHerdApi() : super(Dio());

  final createdTags = <String>[];

  @override
  Future<List<Animal>> fetchAnimals(String farmId) async => [];

  @override
  Future<Animal> createAnimal({
    required String farmId,
    required String tag,
    required String type,
    required String sex,
    String? status,
    String? name,
    DateTime? birthDate,
    double? weightKg,
    bool isPregnant = false,
    DateTime? lastDewormedAt,
    DateTime? lastVaccinatedAt,
    String? notes,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    createdTags.add(tag);
    return Animal(
      id: 'animal-1',
      tag: tag,
      type: type,
      sex: sex,
      status: status ?? 'active',
      name: name,
      birthDate: birthDate,
      weightKg: weightKg,
      isPregnant: isPregnant,
      lastDewormedAt: lastDewormedAt,
      lastVaccinatedAt: lastVaccinatedAt,
      notes: notes,
    );
  }
}
