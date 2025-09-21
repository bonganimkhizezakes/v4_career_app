import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/app/routes/routes.dart';
import 'package:v4_career_app/core/theme/theme_bloc.dart';
import 'package:v4_career_app/features/auth/bloc/auth_bloc.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart'; // New import
import 'package:v4_career_app/repositories/career_repository.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CareerRepository>(
          create: (context) => MockCareerRepository(),
        ),
        RepositoryProvider<UserRepository>(
          create: (context) => MockUserRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeBloc()),
          BlocProvider(
            create: (context) => AuthBloc(
              userRepository: context.read<UserRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => MyPlanBloc(
              userRepository: context.read<UserRepository>(),
            ),
          ),
          BlocProvider( // ProfileBloc is now provided globally
            create: (context) => ProfileBloc(
              userRepository: context.read<UserRepository>(),
            ),
          ),
        ],
        child: const AppView(),
      ),
    );
  }
}

// AppView class remains the same...
class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp.router(
          theme: themeState.themeData,
          routerConfig: AppRouter.getRouter(context.watch<AuthBloc>()),
        );
      },
    );
  }
}