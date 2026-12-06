/*
============================================================================
 File    : result.dart
 Layer   : Core / Error
 Feature : Error Handling
 Purpose : Minimal Either-style result type (no extra package).
           Result<T> is the sealed base; Ok<T> wraps a success value and
           Err<T> wraps a Failure.
 Created : 5-12-2026
 Modified: 5-12-2026
============================================================================
*/

import 'package:solo_traveller_planner/core/error/failures.dart';

/// Minimal Either-style result (no extra package).
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends Result<T> {
  final Failure failure;
  const Err(this.failure);
}