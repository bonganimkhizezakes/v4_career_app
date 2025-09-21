import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/repositories/user_repository.dart' hide MockUserRepository; // This line is corrected
import 'package:v4_career_app/features/auth/bloc/auth_bloc.dart';
import 'package:v4_career_app/models/user.dart';

import 'auth_bloc_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  group('AuthBloc', () {
    late MockUserRepository mockUserRepository;
    final mockUser = User(id: '1', name: 'Test User', email: 'test@test.com');

    setUp(() {
      mockUserRepository = MockUserRepository();
    });

    test('initial state is AuthState.unknown', () {
      expect(
        AuthBloc(userRepository: mockUserRepository).state,
        const AuthState.unknown(),
      );
    });

    blocTest<AuthBloc, AuthState>(
      'emits [authenticated] when LoginRequested is successful',
      setUp: () {
        when(mockUserRepository.getProfile()).thenAnswer((_) async => mockUser);
      },
      build: () => AuthBloc(userRepository: mockUserRepository),
      act: (bloc) => bloc.add(LoginRequested(email: '', password: '')),
      expect: () => [AuthState.authenticated(mockUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [unauthenticated] when LogoutRequested is added',
      build: () => AuthBloc(userRepository: mockUserRepository),
      seed: () => AuthState.authenticated(mockUser),
      act: (bloc) => bloc.add(LogoutRequested()),
      expect: () => [const AuthState.unauthenticated()],
    );
  });
}