import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/models/user.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

// --- EVENTS ---
@immutable
abstract class ProfileEvent {}
class ProfileFetched extends ProfileEvent {}
class EditModeToggled extends ProfileEvent {}
class ProfileNameChanged extends ProfileEvent {
  final String name;
  ProfileNameChanged(this.name);
}
class ProfileUpdateSubmitted extends ProfileEvent {}
class ProfileEditCancelled extends ProfileEvent {}

// --- STATES ---
abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileLoaded extends ProfileState {
  final User user;
  final bool isEditing;
  final User? editedUser;

  const ProfileLoaded({
    required this.user,
    this.isEditing = false,
    this.editedUser,
  });

  // THIS METHOD IS NOW CORRECTED
  ProfileLoaded copyWith({
    User? user,
    bool? isEditing,
    User? editedUser,
    bool clearEditedUser = false, // Flag to explicitly clear the editedUser
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      isEditing: isEditing ?? this.isEditing,
      // If clearEditedUser is true, it becomes null, otherwise standard logic applies.
      editedUser: clearEditedUser ? null : editedUser ?? this.editedUser,
    );
  }
  @override
  List<Object?> get props => [user, isEditing, editedUser];
}
class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object> get props => [message];
}

// --- BLOC ---
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository _userRepository;

  ProfileBloc({required UserRepository userRepository})
      : _userRepository = userRepository,
        super(ProfileInitial()) {
    on<ProfileFetched>(_onProfileFetched);
    on<EditModeToggled>(_onEditModeToggled);
    on<ProfileNameChanged>(_onProfileNameChanged);
    on<ProfileUpdateSubmitted>(_onProfileUpdateSubmitted);
    on<ProfileEditCancelled>(_onProfileEditCancelled);
  }

  Future<void> _onProfileFetched(
      ProfileFetched event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final user = await _userRepository.getProfile();
      emit(ProfileLoaded(user: user));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  void _onEditModeToggled(EditModeToggled event, Emitter<ProfileState> emit) {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      emit(currentState.copyWith(
        isEditing: true,
        editedUser: currentState.user,
      ));
    }
  }

  void _onProfileNameChanged(ProfileNameChanged event, Emitter<ProfileState> emit) {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      emit(currentState.copyWith(
          editedUser: currentState.editedUser?.copyWith(name: event.name)
      ));
    }
  }

  Future<void> _onProfileUpdateSubmitted(
      ProfileUpdateSubmitted event, Emitter<ProfileState> emit) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      if (currentState.editedUser != null) {
        emit(currentState.copyWith(
          isEditing: false,
          user: currentState.editedUser,
          clearEditedUser: true, // Use the new flag to ensure editedUser is nulled
        ));
        await _userRepository.updateProfile(currentState.editedUser!);
        add(ProfileFetched());
      }
    }
  }

  void _onProfileEditCancelled(ProfileEditCancelled event, Emitter<ProfileState> emit) {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      emit(currentState.copyWith(isEditing: false, clearEditedUser: true));
    }
  }
}