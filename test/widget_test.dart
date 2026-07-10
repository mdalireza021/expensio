import 'package:flutter_test/flutter_test.dart';
import 'package:expensio/core/errors/failure.dart';
import 'package:expensio/core/utils/result.dart';

void main() {
  group('Result Pattern Unit Tests', () {
    test('Success returns the success value and isSuccess is true', () {
      const result = Success<int, Failure>(42);
      
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.success, 42);
    });

    test('FailureResult returns the failure object and isFailure is true', () {
      const failure = DatabaseFailure('DB connection failed');
      const result = FailureResult<int, Failure>(failure);
      
      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.failure.message, 'DB connection failed');
    });

    test('fold method executes appropriate callback', () {
      const successResult = Success<String, Failure>('hello');
      final val1 = successResult.fold(
        (success) => success.toUpperCase(),
        (failure) => 'failed',
      );
      expect(val1, 'HELLO');

      const failureResult = FailureResult<String, Failure>(DatabaseFailure('err'));
      final val2 = failureResult.fold(
        (success) => success,
        (failure) => 'fallback',
      );
      expect(val2, 'fallback');
    });
  });
}
