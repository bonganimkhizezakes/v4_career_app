import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/features/career_detail/bloc/career_detail_bloc.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

class CareerDetailScreen extends StatelessWidget {
  final String careerId;
  const CareerDetailScreen({super.key, required this.careerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CareerDetailBloc(
        careerRepository: context.read<CareerRepository>(),
        careerId: careerId,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Career Details'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            BlocBuilder<MyPlanBloc, MyPlanState>(
              builder: (context, state) {
                bool isSaved = false;
                if (state is MyPlanLoadSuccess) {
                  // CORRECTED: Use .savedItems.containsKey() instead of .savedItemIds
                  isSaved = state.savedItems.containsKey(careerId);
                }
                return IconButton(
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                  onPressed: () {
                    final event = isSaved
                        ? MyPlanItemRemoved(itemId: careerId)
                        : MyPlanItemSaved(itemId: careerId, itemType: 'career');
                    context.read<MyPlanBloc>().add(event);
                  },
                );
              },
            )
          ],
        ),
        body: BlocBuilder<CareerDetailBloc, CareerDetailState>(
          builder: (context, state) {
            if (state is CareerDetailLoading || state is CareerDetailInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is CareerDetailLoaded) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.career.title, style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 16),
                    const Text('This is a placeholder description for the career. More details will be added in a future story.'),
                  ],
                ),
              );
            }
            if (state is CareerDetailError) {
              return Center(child: Text('Failed to load details: ${state.message}'));
            }
            return const Center(child: Text('Something went wrong.'));
          },
        ),
      ),
    );
  }
}