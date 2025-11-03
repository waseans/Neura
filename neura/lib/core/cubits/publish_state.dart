part of 'publish_cubit.dart';

/// The base class for all states related to the note publishing action.
abstract class PublishState extends Equatable {
  const PublishState();
  @override
  List<Object> get props => [];
}

/// The initial state before any action is taken.
class PublishInitial extends PublishState {}

/// The state when the publishing API call is in progress.
class PublishInProgress extends PublishState {}

/// The state when the note has been successfully published.
class PublishSuccess extends PublishState {}

/// The state when an error occurred during publishing.
class PublishFailure extends PublishState {
  final String error;
  const PublishFailure(this.error);
  @override
  List<Object> get props => [error];
}
