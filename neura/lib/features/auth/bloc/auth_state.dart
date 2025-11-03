part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final AuthStatus status;
  // You could add a User object here to hold user details

  const AuthState._({this.status = AuthStatus.unknown});

  const AuthState.unknown() : this._();

  const AuthState.authenticated() : this._(status: AuthStatus.authenticated);

  const AuthState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);

  @override
  List<Object> get props => [status];
}
