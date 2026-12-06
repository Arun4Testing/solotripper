import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No internet connection. Please check your network.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('The request timed out. Please try again.');
}

class CityNotFoundFailure extends Failure {
  const CityNotFoundFailure(String city)
    : super('Could not find "$city". Check the spelling.');
}

class ServerFailure extends Failure {
  const ServerFailure()
    : super('The service had a problem. Please try again later.');
}

class CacheFailure extends Failure {
  const CacheFailure() : super('Could not read or write saved trips.');
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class LaunchFailure extends Failure {
  const LaunchFailure() : super('Could not open this on your device.');
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something unexpected went wrong.');
}
