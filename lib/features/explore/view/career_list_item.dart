import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/models/career.dart';

class CareerListItem extends StatelessWidget {
  final Career career;
  const CareerListItem({super.key, required this.career});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GestureDetector(
        onTap: () => context.go('/explore/${career.id}'),
        child: NeumorphicContainer(
          child: ListTile(
            title: Text(career.title),
            trailing: BlocBuilder<MyPlanBloc, MyPlanState>(
              builder: (context, state) {
                bool isSaved = false;
                if (state is MyPlanLoadSuccess) {
                  // CORRECTED: Use .savedItems.containsKey() instead of .savedItemIds
                  isSaved = state.savedItems.containsKey(career.id);
                }
                return IconButton(
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                  onPressed: () {
                    final event = isSaved
                        ? MyPlanItemRemoved(itemId: career.id)
                        : MyPlanItemSaved(itemId: career.id, itemType: 'career');
                    context.read<MyPlanBloc>().add(event);
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}