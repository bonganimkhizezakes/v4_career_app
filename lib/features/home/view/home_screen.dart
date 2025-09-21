import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';
import 'package:v4_career_app/features/auth/bloc/auth_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: GestureDetector(
          onTap: () {
            context.read<AuthBloc>().add(LogoutRequested());
          },
          child: const NeumorphicContainer(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 48),
              child: Text('Logout', style: TextStyle(fontSize: 18)),
            ),
          ),
        ),
      ),
    );
  }
}