import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Failure for authentication errors
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Failure for Firestore/database errors
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Failure for network/connectivity errors
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Failure for validation errors
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Failure for business logic violations
class BusinessLogicFailure extends Failure {
  const BusinessLogicFailure(super.message);
}

/// Failure for permission errors
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// Failure for unexpected errors
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
