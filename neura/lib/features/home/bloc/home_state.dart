part of 'home_bloc.dart';

/// The base abstract class for all states related to the home screen.
abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

/// The initial state of the home screen, before any action has been taken.
class HomeInitial extends HomeState {}

/// The state indicating that the notes are currently being fetched.
/// The UI should show a loading indicator when this state is active.
class HomeLoadInProgress extends HomeState {}

/// The state indicating that the notes have been successfully fetched.
/// It holds the list of notes that the UI will display.
class HomeLoadSuccess extends HomeState {
  final List<NoteModel> notes;

  const HomeLoadSuccess(this.notes);

  @override
  List<Object> get props => [notes];
}

/// The state indicating that an error occurred while fetching the notes.
/// It holds an error message that can be displayed to the user.
class HomeLoadFailure extends HomeState {
  final String error;

  const HomeLoadFailure(this.error);

  @override
  List<Object> get props => [error];
}
