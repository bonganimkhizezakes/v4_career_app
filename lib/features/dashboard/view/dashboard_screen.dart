import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:v4_career_app/features/dashboard/view/widgets/stat_card.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/profile/bloc/profile_bloc.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc(
        myPlanBloc: context.read<MyPlanBloc>(),
        profileBloc: context.read<ProfileBloc>(),
      ),
      child: Theme(
        data: Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).copyWith(
          scaffoldBackgroundColor: const Color(0xFF0F1320),
        )
            : Theme.of(context),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoadSuccess) {
                return GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(16),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    StatCard(
                      title: 'Saved Careers',
                      count: state.savedCareersCount,
                      icon: Icons.work,
                    ),
                    StatCard(
                      title: 'Saved Universities',
                      count: state.savedUniversitiesCount,
                      icon: Icons.school,
                    ),
                    StatCard(
                      title: 'Saved Scholarships',
                      count: state.savedScholarshipsCount,
                      icon: Icons.card_membership,
                    ),
                    StatCard(
                      title: 'Progress Points',
                      count: state.userPoints,
                      icon: Icons.star,
                    ),
                  ],
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}