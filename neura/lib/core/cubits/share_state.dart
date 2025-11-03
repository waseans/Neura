part of 'share_cubit.dart';

/// The base class for all states related to the note sharing action.
abstract class ShareState extends Equatable {
  const ShareState();
  @override
  List<Object> get props => [];
}

/// The initial state before any action is taken.
class ShareInitial extends ShareState {}

/// The state when the sharing API call is in progress.
class ShareInProgress extends ShareState {}

/// The state when the note has been successfully shared.
class ShareSuccess extends ShareState {}

/// The state when an error occurred during sharing.
class ShareFailure extends ShareState {
  final String error;
  const ShareFailure(this.error);
  @override
  List<Object> get props => [error];
}
