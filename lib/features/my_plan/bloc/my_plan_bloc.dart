import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

// --- EVENTS ---
@immutable
abstract class MyPlanEvent {}

class MyPlanItemsLoaded extends MyPlanEvent {}

class MyPlanItemSaved extends MyPlanEvent {
  final String itemId;
  final String itemType;
  MyPlanItemSaved({required this.itemId, required this.itemType});
}

class MyPlanItemRemoved extends MyPlanEvent {
  final String itemId;
  MyPlanItemRemoved({required this.itemId});
}

// --- STATES ---
abstract class MyPlanState extends Equatable {
  const MyPlanState();
  @override
  List<Object> get props => [];
}

class MyPlanInitial extends MyPlanState {}

class MyPlanLoadSuccess extends MyPlanState {
  // State now holds a map of ID -> type
  final Map<String, String> savedItems;
  const MyPlanLoadSuccess(this.savedItems);

  // Getters to filter IDs by type
  List<String> get savedCareerIds => _getIdsByType('career');
  List<String> get savedUniversityIds => _getIdsByType('university');
  List<String> get savedScholarshipIds => _getIdsByType('scholarship');

  List<String> _getIdsByType(String type) {
    return savedItems.entries
        .where((entry) => entry.value == type)
        .map((entry) => entry.key)
        .toList();
  }

  @override
  List<Object> get props => [savedItems];
}

// --- BLOC ---
class MyPlanBloc extends Bloc<MyPlanEvent, MyPlanState> {
  final UserRepository _userRepository;

  MyPlanBloc({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(MyPlanInitial()) {
    on<MyPlanItemsLoaded>(_onMyPlanItemsLoaded);
    on<MyPlanItemSaved>(_onMyPlanItemSaved);
    on<MyPlanItemRemoved>(_onMyPlanItemRemoved);

    add(MyPlanItemsLoaded());
  }

  Future<void> _onMyPlanItemsLoaded(
      MyPlanItemsLoaded event, Emitter<MyPlanState> emit) async {
    final items = await _userRepository.getSavedItems();
    emit(MyPlanLoadSuccess(items));
  }

  Future<void> _onMyPlanItemSaved(
      MyPlanItemSaved event, Emitter<MyPlanState> emit) async {
    await _userRepository.saveItem(event.itemId, event.itemType);
    add(MyPlanItemsLoaded());
  }

  Future<void> _onMyPlanItemRemoved(
      MyPlanItemRemoved event, Emitter<MyPlanState> emit) async {
    await _userRepository.removeItem(event.itemId);
    add(MyPlanItemsLoaded());
  }
}