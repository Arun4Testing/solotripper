import 'package:flutter_test/flutter_test.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';
import 'package:solo_traveller_planner/core/utils/formatters.dart';
import 'package:solo_traveller_planner/core/utils/validators.dart';

void main() {
  group('Failures give readable messages', () {
    test('every failure has a non-empty user-facing message', () {
      final all = <Failure>[
        const NetworkFailure(),
        const TimeoutFailure(),
        const CityNotFoundFailure('X'),
        const ServerFailure(),
        const CacheFailure(),
        const ValidationFailure('bad'),
        const LaunchFailure(),
        const UnknownFailure(),
      ];
      for (final f in all) {
        expect(f.message.trim(), isNotEmpty, reason: f.runtimeType.toString());
      }
    });

    test('failures with the same message are equal (Equatable)', () {
      expect(const NetworkFailure(), const NetworkFailure());
      expect(const CityNotFoundFailure('A'), isNot(const CityNotFoundFailure('B')));
    });
  });

  group('Result', () {
    test('can be switched over exhaustively', () {
      String describe(Result<int> r) => switch (r) {
            Ok(:final value) => 'ok $value',
            Err(:final failure) => 'err ${failure.message}',
          };
      expect(describe(const Ok(1)), 'ok 1');
      expect(describe(const Err(ValidationFailure('no'))), 'err no');
    });
  });

  group('Formatters', () {
    test('inr uses the rupee symbol and Indian digit grouping', () {
      expect(inr(0), '₹0');
      expect(inr(999), '₹999');
      expect(inr(1234567), '₹12,34,567');
    });

    test('fmtIso is yyyy-MM-dd (what the APIs expect)', () {
      expect(fmtIso(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('fmtDate is dd MMM yyyy', () {
      expect(fmtDate(DateTime(2026, 1, 5)), '05 Jan 2026');
    });

    test('dateOnly drops the time of day', () {
      expect(dateOnly(DateTime(2026, 3, 4, 17, 45, 10)), DateTime(2026, 3, 4));
    });
  });

  group('Validators', () {
    test('requiredField rejects null, empty and whitespace', () {
      expect(Validators.requiredField(null), 'Required');
      expect(Validators.requiredField(''), 'Required');
      expect(Validators.requiredField('   '), 'Required');
    });

    test('requiredField accepts real input', () {
      expect(Validators.requiredField('Chennai'), isNull);
    });
  });
}
