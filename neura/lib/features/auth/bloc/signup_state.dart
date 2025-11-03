part of 'signup_bloc.dart';

enum SignupStatus { initial, inProgress, success, failure }

class SignupState extends Equatable {
  final SignupStatus status;
  final String? error;

  const SignupState({this.status = SignupStatus.initial, this.error});

  SignupState copyWith({SignupStatus? status, String? error}) {
    return SignupState(
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, error];
}
