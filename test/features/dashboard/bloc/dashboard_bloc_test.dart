import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart';
import 'package:v4_career_app/models/user.dart';

// Mock BLoCs for testing purposes
class MockMyPlanBloc extends MockBloc<MyPlanEvent, MyPlanState> implements MyPlanBloc {}
class MockProfileBloc extends MockBloc<ProfileEvent, ProfileState> implements ProfileBloc {}

void main() {
  group('DashboardBloc', () {
    late MyPlanBloc mockMyPlanBloc;
    late ProfileBloc mockProfileBloc;

    setUp(() {
      mockMyPlanBloc = MockMyPlanBloc();
      mockProfileBloc = MockProfileBloc();
    });

    blocTest<DashboardBloc, DashboardState>(
      'emits correct counts and points when both source BLoCs update',
      // Arrange: Stub the initial and subsequent states of the source BLoCs
      setUp: () {
        final user = const User(id: '1', name: 'Test', email: 'test@test.com', points: 500);
        whenListen(
          mockMyPlanBloc,
          Stream.fromIterable([
            const MyPlanLoadSuccess({'c1': 'career', 'c2': 'career'}),
          ]),
          initialState: const MyPlanLoadSuccess({}), // Starts empty
        );
        whenListen(
          mockProfileBloc,
          Stream.fromIterable([
            ProfileLoaded(user: user),
          ]),
          initialState: ProfileLoaded(user: user.copyWith(points: 0)), // Starts with 0 points
        );
      },
      // Act: Build the DashboardBloc
      build: () => DashboardBloc(myPlanBloc: mockMyPlanBloc, profileBloc: mockProfileBloc),
      // Assert: The actual emissions include the initial state + updates from each stream in order.
      expect: () => [
        const DashboardLoadSuccess(savedCareersCount: 0, savedUniversitiesCount: 0, savedScholarshipsCount: 0, userPoints: 0),
        const DashboardLoadSuccess(savedCareersCount: 2, savedUniversitiesCount: 0, savedScholarshipsCount: 0, userPoints: 0),
        const DashboardLoadSuccess(savedCareersCount: 2, savedUniversitiesCount: 0, savedScholarshipsCount: 0, userPoints: 500),
      ],
    );
  });
}