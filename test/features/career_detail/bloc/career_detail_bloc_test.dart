import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/career_detail/bloc/career_detail_bloc.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart' hide MockCareerRepository;

import 'career_detail_bloc_test.mocks.dart';

@GenerateMocks([CareerRepository])
void main() {
  group('CareerDetailBloc', () {
    late MockCareerRepository mockCareerRepository;
    final mockCareer = Career(id: '1', title: 'Test Career');

    setUp(() {
      mockCareerRepository = MockCareerRepository();
    });

    blocTest<CareerDetailBloc, CareerDetailState>(
      'emits [Loading, Loaded] when detail fetch is successful',
      setUp: () {
        when(mockCareerRepository.getCareerById('1')).thenAnswer((_) async => mockCareer);
      },
      build: () => CareerDetailBloc(
        careerRepository: mockCareerRepository,
        careerId: '1',
      ),
      expect: () => [
        CareerDetailLoading(),
        CareerDetailLoaded(mockCareer),
      ],
    );

    blocTest<CareerDetailBloc, CareerDetailState>(
      'emits [Loading, Error] when detail fetch fails',
      setUp: () {
        when(mockCareerRepository.getCareerById('1')).thenThrow(Exception('Not found'));
      },
      build: () => CareerDetailBloc(
        careerRepository: mockCareerRepository,
        careerId: '1',
      ),
      expect: () => [
        CareerDetailLoading(),
        const CareerDetailError('Exception: Not found'),
      ],
    );
  });
}