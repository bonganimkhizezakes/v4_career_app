import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/models/scholarship.dart';
import 'package:v4_career_app/models/university.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

// --- EVENTS ---
@immutable
abstract class ExploreEvent {}

class CareersFetched extends ExploreEvent {}
class UniversitiesFetched extends ExploreEvent {}
class ScholarshipsFetched extends ExploreEvent {}
class SearchQueryChanged extends ExploreEvent {
  final String query;
  SearchQueryChanged(this.query);
}


// --- STATES ---
abstract class ExploreState extends Equatable {
  const ExploreState();
  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}

class ExploreLoading extends ExploreState {}

class ExploreLoaded extends ExploreState {
  final List<Career> careers;
  final List<University> universities;
  final List<Scholarship> scholarships;
  final String searchQuery;

  const ExploreLoaded({
    this.careers = const [],
    this.universities = const [],
    this.scholarships = const [],
    this.searchQuery = '',
  });

  // Getters for filtered lists
  List<Career> get filteredCareers => searchQuery.isEmpty
      ? careers
      : careers.where((c) => c.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();

  List<University> get filteredUniversities => searchQuery.isEmpty
      ? universities
      : universities.where((u) => u.name.toLowerCase().contains(searchQuery.toLowerCase())).toList();

  List<Scholarship> get filteredScholarships => searchQuery.isEmpty
      ? scholarships
      : scholarships.where((s) => s.title.toLowerCase().contains(searchQuery.toLowerCase())).toList();

  ExploreLoaded copyWith({
    List<Career>? careers,
    List<University>? universities,
    List<Scholarship>? scholarships,
    String? searchQuery,
  }) {
    return ExploreLoaded(
      careers: careers ?? this.careers,
      universities: universities ?? this.universities,
      scholarships: scholarships ?? this.scholarships,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [careers, universities, scholarships, searchQuery];
}

class ExploreError extends ExploreState {
  final String message;
  const ExploreError(this.message);
  @override
  List<Object> get props => [message];
}


// --- BLOC ---
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final CareerRepository _careerRepository;

  ExploreBloc({required CareerRepository careerRepository})
      : _careerRepository = careerRepository,
        super(const ExploreLoaded()) {
    on<CareersFetched>(_onCareersFetched);
    on<UniversitiesFetched>(_onUniversitiesFetched);
    on<ScholarshipsFetched>(_onScholarshipsFetched);
    on<SearchQueryChanged>(_onSearchQueryChanged);

    add(CareersFetched());
    add(UniversitiesFetched());
    add(ScholarshipsFetched());
  }

  Future<void> _onCareersFetched(
      CareersFetched event, Emitter<ExploreState> emit) async {
    try {
      final careers = await _careerRepository.getCareers();
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(careers: careers));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  Future<void> _onUniversitiesFetched(
      UniversitiesFetched event, Emitter<ExploreState> emit) async {
    try {
      final universities = await _careerRepository.getUniversities();
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(universities: universities));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  Future<void> _onScholarshipsFetched(
      ScholarshipsFetched event, Emitter<ExploreState> emit) async {
    try {
      final scholarships = await _careerRepository.getScholarships();
      final currentState = state as ExploreLoaded;
      emit(currentState.copyWith(scholarships: scholarships));
    } catch (e) {
      emit(ExploreError(e.toString()));
    }
  }

  void _onSearchQueryChanged(
      SearchQueryChanged event, Emitter<ExploreState> emit) {
    final currentState = state as ExploreLoaded;
    emit(currentState.copyWith(searchQuery: event.query));
  }
}