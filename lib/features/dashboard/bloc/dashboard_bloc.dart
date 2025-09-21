import 'dart:async'; // Corrected import
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart';

// --- EVENTS ---
@immutable
abstract class DashboardEvent {}

class _MyPlanStateUpdated extends DashboardEvent {
  final MyPlanLoadSuccess myPlanState;
  _MyPlanStateUpdated(this.myPlanState);
}

class _ProfileStateUpdated extends DashboardEvent {
  final ProfileLoaded profileState;
  _ProfileStateUpdated(this.profileState);
}

// --- STATES ---
abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoadSuccess extends DashboardState {
  final int savedCareersCount;
  final int savedUniversitiesCount;
  final int savedScholarshipsCount;
  final int userPoints;

  const DashboardLoadSuccess({
    this.savedCareersCount = 0,
    this.savedUniversitiesCount = 0,
    this.savedScholarshipsCount = 0,
    this.userPoints = 0,
  });

  DashboardLoadSuccess copyWith({
    int? savedCareersCount,
    int? savedUniversitiesCount,
    int? savedScholarshipsCount,
    int? userPoints,
  }) {
    return DashboardLoadSuccess(
      savedCareersCount: savedCareersCount ?? this.savedCareersCount,
      savedUniversitiesCount: savedUniversitiesCount ?? this.savedUniversitiesCount,
      savedScholarshipsCount: savedScholarshipsCount ?? this.savedScholarshipsCount,
      userPoints: userPoints ?? this.userPoints,
    );
  }

  @override
  List<Object> get props => [
    savedCareersCount,
    savedUniversitiesCount,
    savedScholarshipsCount,
    userPoints,
  ];
}

// --- BLOC ---
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final MyPlanBloc _myPlanBloc;
  final ProfileBloc _profileBloc;
  late final StreamSubscription _myPlanSubscription;
  late final StreamSubscription _profileSubscription;

  DashboardBloc({required MyPlanBloc myPlanBloc, required ProfileBloc profileBloc})
      : _myPlanBloc = myPlanBloc,
        _profileBloc = profileBloc,
        super(const DashboardLoadSuccess()) {
    on<_MyPlanStateUpdated>(_onMyPlanStateUpdated);
    on<_ProfileStateUpdated>(_onProfileStateUpdated);

    _myPlanSubscription = _myPlanBloc.stream.listen((state) {
      if (state is MyPlanLoadSuccess) {
        add(_MyPlanStateUpdated(state));
      }
    });

    _profileSubscription = _profileBloc.stream.listen((state) {
      if (state is ProfileLoaded) {
        add(_ProfileStateUpdated(state));
      }
    });

    // Handle initial states
    final initialMyPlanState = _myPlanBloc.state;
    if (initialMyPlanState is MyPlanLoadSuccess) {
      add(_MyPlanStateUpdated(initialMyPlanState));
    }
    final initialProfileState = _profileBloc.state;
    if (initialProfileState is ProfileLoaded) {
      add(_ProfileStateUpdated(initialProfileState));
    }
  }

  void _onMyPlanStateUpdated(_MyPlanStateUpdated event, Emitter<DashboardState> emit) {
    final currentState = state as DashboardLoadSuccess;
    emit(currentState.copyWith(
      savedCareersCount: event.myPlanState.savedCareerIds.length,
      savedUniversitiesCount: event.myPlanState.savedUniversityIds.length,
      savedScholarshipsCount: event.myPlanState.savedScholarshipIds.length,
    ));
  }

  void _onProfileStateUpdated(_ProfileStateUpdated event, Emitter<DashboardState> emit) {
    final currentState = state as DashboardLoadSuccess;
    emit(currentState.copyWith(userPoints: event.profileState.user.points));
  }

  @override
  Future<void> close() {
    _myPlanSubscription.cancel();
    _profileSubscription.cancel();
    return super.close();
  }
}