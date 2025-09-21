import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:v4_career_app/models/user.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final UserRepository _userRepository;

  AuthBloc({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(const AuthState.unknown()) {
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
      LoginRequested event,
      Emitter<AuthState> emit,
      ) async {
    try {
      // In a real app, we'd use event.email and event.password
      final user = await _userRepository.getProfile();
      emit(AuthState.authenticated(user));
    } catch (e) {
      // Handle login failure
      emit(const AuthState.unauthenticated());
    }
  }

  void _onLogoutRequested(
      LogoutRequested event,
      Emitter<AuthState> emit,
      ) {
    // In a real app, this would also call a method on the repository.
    emit(const AuthState.unauthenticated());
  }
}