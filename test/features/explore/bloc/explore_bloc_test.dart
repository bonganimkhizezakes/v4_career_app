import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:v4_career_app/features/explore/bloc/explore_bloc.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/models/scholarship.dart';
import 'package:v4_career_app/models/university.dart';
import 'package:v4_career_app/repositories/career_repository.dart' hide MockCareerRepository;

import 'explore_bloc_test.mocks.dart';

@GenerateMocks([CareerRepository])
void main() {
  group('ExploreBloc', () {
    late MockCareerRepository mockCareerRepository;
    final mockCareers = [Career(id: '1', title: 'Software Engineer')];
    final mockUniversities = [University(id: 'u1', name: 'Global Tech University')];
    final mockScholarships = [Scholarship(id: 's1', title: 'Future Innovators Scholarship')];

    setUp(() {
      mockCareerRepository = MockCareerRepository();
      when(mockCareerRepository.getCareers()).thenAnswer((_) async => mockCareers);
      when(mockCareerRepository.getUniversities()).thenAnswer((_) async => mockUniversities);
      when(mockCareerRepository.getScholarships()).thenAnswer((_) async => mockScholarships);
    });

    blocTest<ExploreBloc, ExploreState>(
      'emits [ExploreLoaded] with all data on initialization',
      build: () => ExploreBloc(careerRepository: mockCareerRepository),
      expect: () => [
        const ExploreLoaded().copyWith(careers: mockCareers),
        const ExploreLoaded().copyWith(careers: mockCareers, universities: mockUniversities),
        const ExploreLoaded().copyWith(careers: mockCareers, universities: mockUniversities, scholarships: mockScholarships),
      ],
    );

    blocTest<ExploreBloc, ExploreState>(
      'emits state with updated search query on SearchQueryChanged',
      build: () => ExploreBloc(careerRepository: mockCareerRepository),
      // Skip the initial fetch states
      skip: 3,
      act: (bloc) => bloc.add(SearchQueryChanged('Software')),
      expect: () => [
        const ExploreLoaded().copyWith(
          careers: mockCareers,
          universities: mockUniversities,
          scholarships: mockScholarships,
          searchQuery: 'Software',
        ),
      ],
    );
  });

  group('ExploreLoaded State', () {
    final fullState = ExploreLoaded(
      careers: [
        Career(id: '1', title: 'Software Engineer'),
        Career(id: '2', title: 'Product Manager'),
      ],
      universities: [
        University(id: 'u1', name: 'Global Tech University')
      ],
    );

    test('filteredCareers returns correct list when query matches', () {
      final filteredState = fullState.copyWith(searchQuery: 'Software');
      expect(filteredState.filteredCareers.length, 1);
      expect(filteredState.filteredCareers.first.title, 'Software Engineer');
    });

    test('filteredCareers returns full list when query is empty', () {
      expect(fullState.filteredCareers.length, 2);
    });

    test('filtering is case-insensitive', () {
      final filteredState = fullState.copyWith(searchQuery: 'product');
      expect(filteredState.filteredCareers.length, 1);
      expect(filteredState.filteredCareers.first.title, 'Product Manager');
    });
  });
}