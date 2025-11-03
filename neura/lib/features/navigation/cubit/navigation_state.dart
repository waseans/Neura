part of 'navigation_cubit.dart';

/// Represents the state of the navigation, which is just the current tab's index.
class NavigationState extends Equatable {
  final int index;

  const NavigationState({required this.index});

  @override
  List<Object> get props => [index];
}
