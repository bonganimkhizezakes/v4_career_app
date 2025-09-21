import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/repositories/user_repository.dart' hide MockUserRepository;

import 'my_plan_bloc_test.mocks.dart';

@GenerateMocks([UserRepository])
void main() {
  group('MyPlanBloc', () {
    late MockUserRepository mockUserRepository;

    setUp(() {
      mockUserRepository = MockUserRepository();
    });

    blocTest<MyPlanBloc, MyPlanState>(
      'emits [MyPlanLoadSuccess] with saved items when loaded.',
      setUp: () {
        when(mockUserRepository.getSavedItems())
            .thenAnswer((_) async => {'1': 'career', 'u2': 'university'});
      },
      build: () => MyPlanBloc(userRepository: mockUserRepository),
      expect: () => [
        isA<MyPlanLoadSuccess>().having(
                (s) => s.savedItems, 'savedItems', {'1': 'career', 'u2': 'university'}),
      ],
    );

    blocTest<MyPlanBloc, MyPlanState>(
      'calls saveItem and reloads items when MyPlanItemSaved is added.',
      setUp: () {
        when(mockUserRepository.saveItem(any, any)).thenAnswer((_) async {});
        when(mockUserRepository.getSavedItems()).thenAnswer((_) async => {'1': 'career'});
      },
      build: () => MyPlanBloc(userRepository: mockUserRepository),
      act: (bloc) => bloc.add(MyPlanItemSaved(itemId: '1', itemType: 'career')),
      expect: () => [
        isA<MyPlanLoadSuccess>().having((s) => s.savedItems, 'savedItems', {'1': 'career'}),
      ],
      verify: (_) {
        verify(mockUserRepository.saveItem('1', 'career')).called(1);
      },
    );

    blocTest<MyPlanBloc, MyPlanState>(
      'calls removeItem and reloads items when MyPlanItemRemoved is added.',
      setUp: () {
        when(mockUserRepository.removeItem(any)).thenAnswer((_) async {});
        when(mockUserRepository.getSavedItems()).thenAnswer((_) async => {'2': 'career'});
      },
      build: () => MyPlanBloc(userRepository: mockUserRepository)
        ..emit(const MyPlanLoadSuccess({'1': 'career', '2': 'career'})),
      act: (bloc) => bloc.add(MyPlanItemRemoved(itemId: '1')),
      expect: () => [
        isA<MyPlanLoadSuccess>().having((s) => s.savedItems, 'savedItems', {'2': 'career'}),
      ],
      verify: (_) {
        verify(mockUserRepository.removeItem('1')).called(1);
      },
    );
  });
}