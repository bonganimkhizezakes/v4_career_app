import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';
import 'package:v4_career_app/features/explore/bloc/explore_bloc.dart';
import 'package:v4_career_app/features/explore/view/career_list_item.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ExploreBloc(
        careerRepository: context.read<CareerRepository>(),
      ),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: NeumorphicContainer(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                onChanged: (query) {
                  context.read<ExploreBloc>().add(SearchQueryChanged(query));
                },
              ),
            ),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Careers'),
                Tab(text: 'Universities'),
                Tab(text: 'Scholarships'),
              ],
            ),
          ),
          body: BlocBuilder<ExploreBloc, ExploreState>(
            builder: (context, state) {
              if (state is ExploreLoaded) {
                return TabBarView(
                  children: [
                    // Careers List
                    ListView.builder(
                      itemCount: state.filteredCareers.length,
                      itemBuilder: (context, index) {
                        return CareerListItem(career: state.filteredCareers[index]);
                      },
                    ),
                    // Universities List
                    ListView.builder(
                      itemCount: state.filteredUniversities.length,
                      itemBuilder: (context, index) {
                        final university = state.filteredUniversities[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: NeumorphicContainer(child: ListTile(title: Text(university.name))),
                        );
                      },
                    ),
                    // Scholarships List
                    ListView.builder(
                      itemCount: state.filteredScholarships.length,
                      itemBuilder: (context, index) {
                        final scholarship = state.filteredScholarships[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: NeumorphicContainer(child: ListTile(title: Text(scholarship.title))),
                        );
                      },
                    ),
                  ],
                );
              }
              if (state is ExploreError) {
                return Center(child: Text('Failed to load data: ${state.message}'));
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}