class Failure {
  final String message;
  final StackTrace? stackTrace;
  
  const Failure(this.message, [this.stackTrace]);
  
  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  NetworkFailure(String message, [StackTrace? stackTrace]) : super(message, stackTrace);
}

class AuthFailure extends Failure {
  AuthFailure(String message, [StackTrace? stackTrace]) : super(message, stackTrace);
}

class DatabaseFailure extends Failure {
  DatabaseFailure(String message, [StackTrace? stackTrace]) : super(message, stackTrace);
}

class PermissionFailure extends Failure {
  PermissionFailure(String message, [StackTrace? stackTrace]) : super(message, stackTrace);
}

class ValidationFailure extends Failure {
  ValidationFailure(String message, [StackTrace? stackTrace]) : super(message, stackTrace);
}