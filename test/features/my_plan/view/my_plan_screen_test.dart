import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/my_plan/view/my_plan_screen.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart' hide MockCareerRepository;
import 'package:v4_career_app/repositories/user_repository.dart' hide MockUserRepository;

import 'my_plan_screen_test.mocks.dart';

@GenerateMocks([CareerRepository, UserRepository])
void main() {
  late MockCareerRepository mockCareerRepository;
  late MockUserRepository mockUserRepository;
  late MyPlanBloc myPlanBloc;

  final mockCareer = const Career(id: '1', title: 'Test Career');

  setUp(() {
    mockCareerRepository = MockCareerRepository();
    mockUserRepository = MockUserRepository();
    myPlanBloc = MyPlanBloc(userRepository: mockUserRepository);
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<CareerRepository>.value(value: mockCareerRepository),
          RepositoryProvider<UserRepository>.value(value: mockUserRepository),
        ],
        child: BlocProvider.value(
          value: myPlanBloc,
          child: const MyPlanScreen(),
        ),
      ),
    );
  }

  testWidgets('shows empty message when no items are saved', (tester) async {
    // ARRANGE: Stub the method call to return an empty map.
    when(mockUserRepository.getSavedItems()).thenAnswer((_) async => {});

    // ACT
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.text("You haven't saved any items yet."), findsOneWidget);
  });

  testWidgets('shows saved items after fetching details', (tester) async {
    // ARRANGE
    // Stub the user repo to return a saved item.
    when(mockUserRepository.getSavedItems()).thenAnswer((_) async => {'1': 'career'});
    // Stub the career repo to return the details for that saved item
    when(mockCareerRepository.getCareerById('1')).thenAnswer((_) async => mockCareer);

    // ACT
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // ASSERT
    expect(find.text('Test Career'), findsOneWidget);
    expect(find.text("You haven't saved any items yet."), findsNothing);
  });
}