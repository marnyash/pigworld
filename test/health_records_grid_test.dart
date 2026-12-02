import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proj/features/auth/domain/entities/farm.dart';
import 'package:proj/features/auth/domain/entities/session.dart';
import 'package:proj/features/auth/domain/entities/user.dart';
import 'package:proj/features/auth/presentation/providers/auth_provider.dart';
import 'package:proj/features/health/domain/entities/health_record.dart';
import 'package:proj/features/health/presentation/pages/health_page.dart';
import 'package:proj/features/health/presentation/providers/health_providers.dart';
import 'package:proj/features/herd/domain/entities/animal.dart';
import 'package:proj/features/herd/presentation/providers/herd_provider.dart';
import 'package:proj/l10n/generated/app_localizations.dart';
import 'package:proj/security/authorization/roles.dart';

void main() {
  testWidgets('Health records tab shows every pig with its latest record', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_TestAuthNotifier.new),
          herdProvider.overrideWith(_TestHerdNotifier.new),
          healthRecordsProvider.overrideWith(_TestHealthRecordsNotifier.new),
          healthAlertsProvider.overrideWith((ref) async => []),
          vaccinationScheduleProvider.overrideWith((ref) async => []),
          treatmentRecordsProvider.overrideWith((ref) async => []),
          healthAnalyticsProvider.overrideWith((ref) async => {}),
          healthOverviewProvider.overrideWith((ref) async => {}),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HealthPage(initialTypeFilter: 'treatment'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pigs and their records'), findsOneWidget);
    expect(find.text('PIG-001'), findsOneWidget);
    expect(find.text('PIG-002'), findsOneWidget);
    expect(find.textContaining('Hoof check'), findsWidgets);
    expect(find.text('No records yet'), findsOneWidget);
    expect(find.text('Medication'), findsNothing);
  });
}

class _TestAuthNotifier extends AuthNotifier {
  @override
  AsyncValue<Session?> build() => AsyncData(
    Session(
      accessToken: 'token',
      refreshToken: 'refresh',
      user: const User(
        id: 'owner-1',
        name: 'Owner',
        email: 'owner@example.com',
        role: UserRole.farmOwner,
      ),
      farms: const [Farm(id: 'farm-1', name: 'Test Farm')],
      selectedFarm: const Farm(id: 'farm-1', name: 'Test Farm'),
    ),
  );
}

class _TestHerdNotifier extends HerdNotifier {
  @override
  Future<List<Animal>> build() async => const [
    Animal(
      id: '17',
      tag: 'PIG-001',
      type: 'sow',
      sex: 'female',
      status: 'active',
    ),
    Animal(
      id: '18',
      tag: 'PIG-002',
      type: 'boar',
      sex: 'male',
      status: 'active',
    ),
  ];
}

class _TestHealthRecordsNotifier extends HealthRecordsNotifier {
  @override
  Future<List<HealthRecord>> build() async {
    final now = DateTime(2026, 1, 1);
    return [
      HealthRecord(
        id: 'record-1',
        farmId: 'farm-1',
        pigId: '17',
        type: 'treatment',
        status: 'healthy',
        symptoms: const [],
        diagnosis: 'Hoof check',
        visitDate: now,
        attachmentUrls: const [],
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}
