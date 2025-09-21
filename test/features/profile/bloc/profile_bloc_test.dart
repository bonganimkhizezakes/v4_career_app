import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart';
import 'package:v4_career_app/models/user.dart';
import 'package:v4_career_app/repositories/user_repository.dart' hide MockUserRepository;

import 'profile_bloc_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  group('ProfileBloc', () {
    late MockUserRepository mockUserRepository;
    final mockUser = const User(id: '1', name: 'Test User', email: 'test@test.com', points: 1250);

    setUp(() {
      mockUserRepository = MockUserRepository();
    });

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileLoaded] when ProfileFetched is successful',
      build: () => ProfileBloc(userRepository: mockUserRepository),
      setUp: () {
        when(mockUserRepository.getProfile()).thenAnswer((_) async => mockUser);
      },
      act: (bloc) => bloc.add(ProfileFetched()),
      expect: () => [
        ProfileLoading(),
        ProfileLoaded(user: mockUser),
      ],
    );

    blocTest<ProfileBloc, ProfileState>(
      'emits [isEditing: true] when EditModeToggled is added',
      build: () => ProfileBloc(userRepository: mockUserRepository),
      seed: () => ProfileLoaded(user: mockUser),
      act: (bloc) => bloc.add(EditModeToggled()),
      expect: () => [
        ProfileLoaded(user: mockUser, isEditing: true, editedUser: mockUser),
      ],
    );

    // CORRECTED: Moved this variable outside the test so it's accessible in setUp and expect
    final updatedUser = mockUser.copyWith(name: 'Updated Name');

    blocTest<ProfileBloc, ProfileState>(
      'calls updateProfile and re-fetches user on ProfileUpdateSubmitted',
      setUp: () {
        when(mockUserRepository.updateProfile(any)).thenAnswer((_) async {});
        when(mockUserRepository.getProfile()).thenAnswer((_) async => updatedUser);
      },
      build: () => ProfileBloc(userRepository: mockUserRepository),
      seed: () => ProfileLoaded(
        user: mockUser,
        isEditing: true,
        editedUser: updatedUser,
      ),
      act: (bloc) => bloc.add(ProfileUpdateSubmitted()),
      expect: () => [
        ProfileLoaded(user: updatedUser, isEditing: false, editedUser: null),
        ProfileLoading(),
        ProfileLoaded(user: updatedUser),
      ],
      verify: (_) {
        verify(mockUserRepository.updateProfile(updatedUser)).called(1);
      },
    );
  });
}