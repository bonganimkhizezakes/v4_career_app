import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/core/theme/theme_bloc.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc(
        userRepository: context.read<UserRepository>(),
      ),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded && state.editedUser != null) {
            if (_nameController.text != state.editedUser!.name) {
              _nameController.text = state.editedUser!.name;
            }
          }
        },
        builder: (context, state) {
          final bloc = context.read<ProfileBloc>();
          bool isEditing = (state is ProfileLoaded) ? state.isEditing : false;

          return Scaffold(
            appBar: AppBar(
              title: const Text('Profile'),
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: [
                if (state is ProfileLoaded)
                  if (isEditing) ...[
                    IconButton(
                      icon: const Icon(Icons.cancel),
                      onPressed: () => bloc.add(ProfileEditCancelled()),
                    ),
                    IconButton(
                      icon: const Icon(Icons.save),
                      onPressed: () => bloc.add(ProfileUpdateSubmitted()),
                    ),
                  ] else
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => bloc.add(EditModeToggled()),
                    )
              ],
            ),
            body: Builder(
              builder: (context) {
                if (state is ProfileLoading || state is ProfileInitial) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ProfileLoaded) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        NeumorphicContainer(
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: const Text('Name'),
                            subtitle: isEditing
                                ? TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(border: InputBorder.none),
                              onChanged: (name) => bloc.add(ProfileNameChanged(name)),
                            )
                                : Text(state.user.name),
                          ),
                        ),
                        const SizedBox(height: 16),
                        NeumorphicContainer(
                          child: ListTile(
                            leading: const Icon(Icons.email),
                            title: const Text('Email'),
                            subtitle: Text(state.user.email),
                          ),
                        ),
                        const SizedBox(height: 32),
                        // Temporary button to test theme toggling
                        ElevatedButton(
                          onPressed: () => context.read<ThemeBloc>().add(ThemeToggled()),
                          child: const Text('Toggle Theme'),
                        ),
                      ],
                    ),
                  );
                }
                if (state is ProfileError) {
                  return Center(child: Text('Failed to load profile: ${state.message}'));
                }
                return const Center(child: Text('Something went wrong.'));
              },
            ),
          );
        },
      ),
    );
  }
}