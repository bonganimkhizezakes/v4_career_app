import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

// --- EVENTS ---
@immutable
abstract class MyPlanDetailsEvent {}
class _MyPlanIdsChanged extends MyPlanDetailsEvent {
  final List<String> ids;
  _MyPlanIdsChanged(this.ids);
}
class _FetchDetails extends MyPlanDetailsEvent {}

// --- STATES ---
abstract class MyPlanDetailsState extends Equatable {
  const MyPlanDetailsState();
  @override
  List<Object> get props => [];
}

class MyPlanDetailsInitial extends MyPlanDetailsState {}
class MyPlanDetailsLoading extends MyPlanDetailsState {}
class MyPlanDetailsLoaded extends MyPlanDetailsState {
  final List<Career> savedCareers;
  const MyPlanDetailsLoaded(this.savedCareers);
  @override
  List<Object> get props => [savedCareers];
}
class MyPlanDetailsError extends MyPlanDetailsState {}

// --- BLOC ---
class MyPlanDetailsBloc extends Bloc<MyPlanDetailsEvent, MyPlanDetailsState> {
  final MyPlanBloc _myPlanBloc;
  final CareerRepository _careerRepository;
  late final StreamSubscription _myPlanSubscription;

  MyPlanDetailsBloc({
    required MyPlanBloc myPlanBloc,
    required CareerRepository careerRepository,
  })  : _myPlanBloc = myPlanBloc,
        _careerRepository = careerRepository,
        super(MyPlanDetailsInitial()) {
    on<_MyPlanIdsChanged>((event, emit) => add(_FetchDetails()));
    on<_FetchDetails>(_onFetchDetails);

    // Listen to the main MyPlanBloc for changes
    _myPlanSubscription = _myPlanBloc.stream.listen((state) {
      if (state is MyPlanLoadSuccess) {
        add(_MyPlanIdsChanged(state.savedCareerIds));
      }
    });

    // Initial fetch
    if (_myPlanBloc.state is MyPlanLoadSuccess) {
      add(_MyPlanIdsChanged((_myPlanBloc.state as MyPlanLoadSuccess).savedCareerIds));
    }
  }

  Future<void> _onFetchDetails(
      _FetchDetails event, Emitter<MyPlanDetailsState> emit) async {
    emit(MyPlanDetailsLoading());
    try {
      final ids = (_myPlanBloc.state as MyPlanLoadSuccess).savedCareerIds;
      if (ids.isEmpty) {
        emit(const MyPlanDetailsLoaded([]));
        return;
      }
      final careers = await Future.wait(
        ids.map((id) => _careerRepository.getCareerById(id)),
      );
      emit(MyPlanDetailsLoaded(careers));
    } catch (_) {
      emit(MyPlanDetailsError());
    }
  }

  @override
  Future<void> close() {
    _myPlanSubscription.cancel();
    return super.close();
  }
}