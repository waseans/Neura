part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

/// Dispatched when the user requests to log out.
class AuthLogoutRequested extends AuthEvent {}

/// An internal event used to update the BLoC's state when the
/// repository's status stream emits a new value.
class _AuthStatusChanged extends AuthEvent {
  final AuthStatus status;
  const _AuthStatusChanged(this.status);
  @override
  List<Object> get props => [status];
}
