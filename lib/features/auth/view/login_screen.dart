import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:v4_career_app/core/widgets/neumorphic_container.dart';
import 'package:v4_career_app/features/auth/bloc/auth_bloc.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Welcome', style: TextStyle(fontSize: 32)),
              const SizedBox(height: 48),
              NeumorphicContainer(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              NeumorphicContainer(
                child: TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              GestureDetector(
                onTap: () {
                  context.read<AuthBloc>().add(
                    LoginRequested(email: 'test', password: 'test'),
                  );
                },
                child: const NeumorphicContainer(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 48),
                    child: Text('Login', style: TextStyle(fontSize: 18)),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}