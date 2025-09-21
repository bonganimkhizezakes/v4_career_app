import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

// --- EVENTS ---
@immutable
abstract class CareerDetailEvent {}

class FetchCareerDetail extends CareerDetailEvent {}

// --- STATES ---
abstract class CareerDetailState extends Equatable {
  const CareerDetailState();
  @override
  List<Object> get props => [];
}

class CareerDetailInitial extends CareerDetailState {}

class CareerDetailLoading extends CareerDetailState {}

class CareerDetailLoaded extends CareerDetailState {
  final Career career;
  const CareerDetailLoaded(this.career);
  @override
  List<Object> get props => [career];
}

class CareerDetailError extends CareerDetailState {
  final String message;
  const CareerDetailError(this.message);
  @override
  List<Object> get props => [message];
}

// --- BLOC ---
class CareerDetailBloc extends Bloc<CareerDetailEvent, CareerDetailState> {
  final CareerRepository _careerRepository;
  final String _careerId;

  CareerDetailBloc({
    required CareerRepository careerRepository,
    required String careerId,
  })  : _careerRepository = careerRepository,
        _careerId = careerId,
        super(CareerDetailInitial()) {
    on<FetchCareerDetail>(_onFetchCareerDetail);
    add(FetchCareerDetail());
  }

  Future<void> _onFetchCareerDetail(
      FetchCareerDetail event,
      Emitter<CareerDetailState> emit,
      ) async {
    emit(CareerDetailLoading());
    try {
      final career = await _careerRepository.getCareerById(_careerId);
      emit(CareerDetailLoaded(career));
    } catch (e) {
      emit(CareerDetailError(e.toString()));
    }
  }
}