import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';
import 'package:v4_career_app/core/theme/app_theme.dart';

// --- EVENT ---
@immutable
abstract class ThemeEvent {}

class ThemeToggled extends ThemeEvent {}

// --- STATE ---
class ThemeState extends Equatable {
  final ThemeData themeData;
  const ThemeState(this.themeData);

  @override
  List<Object> get props => [themeData];
}

// --- BLOC ---
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  // Start with the dark theme as default
  ThemeBloc() : super(ThemeState(AppThemes.darkTheme)) {
    on<ThemeToggled>(_onThemeToggled);
  }

  void _onThemeToggled(ThemeToggled event, Emitter<ThemeState> emit) {
    if (state.themeData.brightness == Brightness.dark) {
      emit(ThemeState(AppThemes.lightTheme));
    } else {
      emit(ThemeState(AppThemes.darkTheme));
    }
  }
}