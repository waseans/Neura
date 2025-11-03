import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../bloc/signup_bloc.dart';
import 'widgets/signup_form.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: BlocProvider(
        create: (context) =>
            SignupBloc(authRepository: context.read<AuthRepository>()),
        child: const SignupView(),
      ),
    );
  }
}

class SignupView extends StatelessWidget {
  const SignupView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocListener<SignupBloc, SignupState>(
      listener: (context, state) {
        if (state.status == SignupStatus.success) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Account created! Please log in.')),
            );
          Navigator.of(context).pop(); // Go back to the login page
        }
        if (state.status == SignupStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('Signup Failed: ${state.error}')),
            );
        }
      },
      child: const Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          child: SignupForm(),
        ),
      ),
    );
  }
}
