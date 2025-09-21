part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  LoginRequested({required this.email, required this.password});
}

class LogoutRequested extends AuthEvent {}

// Event to check initial auth status
class AuthStatusChanged extends AuthEvent {
  final User? user;
  AuthStatusChanged(this.user);
}