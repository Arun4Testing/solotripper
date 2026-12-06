import 'package:solo_traveller_planner/core/error/exceptions.dart';
import 'package:solo_traveller_planner/core/error/failures.dart';
import 'package:solo_traveller_planner/core/result.dart';

/// Runs a data-source call and converts exceptions into a [Failure] result.
Future<Result<T>> guardCall<T>(Future<T> Function() call) async {
  try {
    return Ok<T>(await call());
  } on NetworkException {
    return Err<T>(const NetworkFailure());
  } on ApiTimeoutException {
    return Err<T>(const TimeoutFailure());
  } on CityNotFoundException catch (e) {
    return Err<T>(CityNotFoundFailure(e.city));
  } on ServerException {
    return Err<T>(const ServerFailure());
  } catch (_) {
    return Err<T>(const UnknownFailure());
  }
}
