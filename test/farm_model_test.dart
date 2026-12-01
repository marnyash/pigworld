import 'package:flutter_test/flutter_test.dart';
import 'package:proj/features/auth/data/models/farm_model.dart';

void main() {
  group('FarmModel subscription plan parsing', () {
    test('parses a subscription plan code string', () {
      final farm = FarmModel.fromJson({
        'id': 1,
        'name': 'Test Farm',
        'subscription_plan': 'starter',
      });

      expect(farm.subscriptionPlan, 'starter');
    });

    test('parses a subscription plan relationship object', () {
      final farm = FarmModel.fromJson({
        'id': 1,
        'name': 'Test Farm',
        'subscription_plan': {'code': 'growth'},
      });

      expect(farm.subscriptionPlan, 'growth');
    });

    test('parses a nested subscription relationship', () {
      final farm = FarmModel.fromJson({
        'id': 1,
        'name': 'Test Farm',
        'subscription': {
          'plan': {'plan_code': 'enterprise'},
        },
      });

      expect(farm.subscriptionPlan, 'enterprise');
    });
  });
}
