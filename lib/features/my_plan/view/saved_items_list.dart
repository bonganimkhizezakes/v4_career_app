import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/features/explore/view/career_list_item.dart';
import 'package:v4_career_app/features/my_plan/bloc/my_plan_bloc.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

// This is a reusable widget to display a list of saved items of a specific type
class SavedItemsList extends StatefulWidget {
  final List<String> itemIds;
  final String itemType; // e.g., 'career', 'university'

  const SavedItemsList({super.key, required this.itemIds, required this.itemType});

  @override
  State<SavedItemsList> createState() => _SavedItemsListState();
}

class _SavedItemsListState extends State<SavedItemsList> {
  Future<List<dynamic>>? _detailsFuture;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  @override
  void didUpdateWidget(SavedItemsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemIds != oldWidget.itemIds) {
      _fetchDetails();
    }
  }

  void _fetchDetails() {
    final repo = context.read<CareerRepository>();
    // In a real app, you'd have different repositories
    // For now, we only have Career details to fetch.
    if (widget.itemType == 'career' && widget.itemIds.isNotEmpty) {
      setState(() {
        _detailsFuture = Future.wait(
          widget.itemIds.map((id) => repo.getCareerById(id)).toList(),
        );
      });
    } else {
      setState(() {
        _detailsFuture = Future.value([]); // No items or other types
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemIds.isEmpty) {
      return Center(child: Text('No saved ${widget.itemType}s yet.'));
    }

    return FutureBuilder<List<dynamic>>(
      future: _detailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No saved ${widget.itemType}s yet.'));
        }

        final items = snapshot.data!;
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            // For now, we only know how to display careers
            if (item is Career) {
              return Dismissible(
                key: Key(item.id),
                onDismissed: (direction) {
                  context.read<MyPlanBloc>().add(MyPlanItemRemoved(itemId: item.id));
                },
                background: Container(color: Colors.red),
                child: CareerListItem(career: item),
              );
            }
            return ListTile(title: Text('Unsupported item type: ${item.runtimeType}'));
          },
        );
      },
    );
  }
}