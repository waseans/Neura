import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'navigation_state.dart';

/// A simple [Cubit] to manage the state of the bottom navigation bar.
class NavigationCubit extends Cubit<NavigationState> {
  /// The initial state is the first tab (index 0).
  NavigationCubit() : super(const NavigationState(index: 0));

  /// Emits a new state with the given index to update the active tab.
  void changeTab(int index) {
    emit(NavigationState(index: index));
  }
}
