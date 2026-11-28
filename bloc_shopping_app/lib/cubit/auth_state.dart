
import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Initial state.
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Loading state.
class AuthLoading extends AuthState {
  const AuthLoading();
}

// Successful authentication.
class AuthSuccess extends AuthState {
  final String username;
  final String email;

  const AuthSuccess({
    required this.username,
    required this.email,
  });

  @override
  List<Object?> get props => [username, email];
}

// Authentication error.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
