part of 'home_bloc.dart';

/// The base abstract class for all events related to the home screen.
/// Extending Equatable allows for easy value comparison.
abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

/// Event dispatched when the UI requests to fetch the list of notes.
/// This is typically called when the home screen is first loaded.
class HomeNotesFetched extends HomeEvent {}
