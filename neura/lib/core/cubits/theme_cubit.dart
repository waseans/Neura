import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A simple Cubit to manage the application's theme mode.
class ThemeCubit extends Cubit<ThemeMode> {
  // The initial state is to follow the system's theme setting.
  ThemeCubit() : super(ThemeMode.system);

  /// Emits a new [ThemeMode] to update the entire app's theme.
  void changeTheme(ThemeMode themeMode) {
    emit(themeMode);
  }
}
