import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:v4_career_app/app/view/main_scaffold.dart';
import 'package:v4_career_app/features/auth/bloc/auth_bloc.dart';
import 'package:v4_career_app/features/auth/view/login_screen.dart';
import 'package:v4_career_app/features/career_detail/view/career_detail_screen.dart';
import 'package:v4_career_app/features/dashboard/view/dashboard_screen.dart'; // New
import 'package:v4_career_app/features/explore/view/explore_screen.dart';
import 'package:v4_career_app/features/my_plan/view/my_plan_screen.dart';
import 'package:v4_career_app/features/profile/view/profile_screen.dart';

// GoRouterRefreshStream class remains the same...
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.asBroadcastStream().listen((_) => notifyListeners());
  }
}

class AppRouter {
  static GoRouter getRouter(AuthBloc authBloc) {
    final rootNavigatorKey = GlobalKey<NavigatorState>();

    return GoRouter(
      navigatorKey: rootNavigatorKey,
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      initialLocation: '/dashboard', // New default location
      routes: [
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) {
            return MainScaffold(child: child);
          },
          routes: [
            GoRoute( // New
              path: '/dashboard',
              name: 'dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
                path: '/explore',
                name: 'explore',
                builder: (context, state) => const ExploreScreen(),
                routes: [
                  GoRoute(
                    path: ':careerId',
                    name: 'careerDetails',
                    builder: (context, state) {
                      final careerId = state.pathParameters['careerId']!;
                      return CareerDetailScreen(careerId: careerId);
                    },
                  ),
                ]),
            GoRoute(
              path: '/my-plan',
              name: 'my-plan',
              builder: (context, state) => const MyPlanScreen(),
            ),
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
      redirect: (context, state) {
        final authState = authBloc.state;
        final onLoginPage = state.matchedLocation == '/login';

        if (authState.status != AuthStatus.authenticated) {
          return onLoginPage ? null : '/login';
        }

        if (onLoginPage) {
          return '/dashboard'; // New default location
        }

        return null;
      },
    );
  }
}