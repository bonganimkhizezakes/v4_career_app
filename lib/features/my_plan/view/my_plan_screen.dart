import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/features/my_plan/view/saved_items_list.dart';

class MyPlanScreen extends StatelessWidget {
  const MyPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Plan'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Careers'),
              Tab(text: 'Universities'),
              Tab(text: 'Scholarships'),
            ],
          ),
        ),
        body: BlocBuilder<MyPlanBloc, MyPlanState>(
          builder: (context, state) {
            if (state is MyPlanLoadSuccess) {
              return TabBarView(
                children: [
                  SavedItemsList(
                    itemIds: state.savedCareerIds,
                    itemType: 'career',
                  ),
                  SavedItemsList(
                    itemIds: state.savedUniversityIds,
                    itemType: 'university',
                  ),
                  SavedItemsList(
                    itemIds: state.savedScholarshipIds,
                    itemType: 'scholarship',
                  ),
                ],
              );
            }
            // Show a loading indicator until the initial list of IDs is loaded
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}