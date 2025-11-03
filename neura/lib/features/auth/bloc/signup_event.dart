part of 'signup_bloc.dart';

abstract class SignupEvent extends Equatable {
  const SignupEvent();
  @override
  List<Object> get props => [];
}

/// Dispatched when the user presses the submit button.
class SignupSubmitted extends SignupEvent {
  final String username;
  final String email;
  final String phoneNumber;
  final String password;

  const SignupSubmitted({
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.password,
  });
}
