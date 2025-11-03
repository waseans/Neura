import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/cubits/theme_cubit.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../bloc/profile_bloc.dart';

/// This widget provides the [ProfileBloc] to the [SettingsView].
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProfileBloc(
            // It reads the AuthRepository that's already provided at the top of the app.
            authRepository: context.read<AuthRepository>(),
          )..add(
            ProfileFetched(),
          ), // Immediately fetch the profile when the page is created.
      child: const SettingsView(),
    );
  }
}

/// This widget builds the actual UI for the settings screen.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: theme.textTheme.headlineMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Profile Section --- //
          Text('Profile', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: BlocBuilder<ProfileBloc, ProfileState>(
              builder: (context, state) {
                // Show a loading spinner while the profile is being fetched.
                if (state.status == ProfileStatus.loading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                // On success, display the user's information.
                if (state.status == ProfileStatus.success &&
                    state.user != null) {
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(Iconsax.user),
                        title: const Text('Username'),
                        subtitle: Text(state.user!.username),
                      ),
                      ListTile(
                        leading: const Icon(Iconsax.direct),
                        title: const Text('Email'),
                        subtitle: Text(state.user!.email),
                      ),
                    ],
                  );
                }
                // Handle initial and failure states by showing an error message.
                return ListTile(
                  leading: const Icon(Iconsax.danger, color: Colors.red),
                  title: const Text('Could not load profile'),
                  subtitle: Text(state.error ?? 'Please try again later.'),
                );
              },
            ),
          ),
          const Divider(height: 48),

          // --- Appearance Section --- //
          Text('Appearance', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, currentMode) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      RadioListTile<ThemeMode>(
                        title: const Text('System Default'),
                        value: ThemeMode.system,
                        groupValue: currentMode,
                        onChanged: (value) =>
                            context.read<ThemeCubit>().changeTheme(value!),
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Light Mode'),
                        value: ThemeMode.light,
                        groupValue: currentMode,
                        onChanged: (value) =>
                            context.read<ThemeCubit>().changeTheme(value!),
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Dark Mode'),
                        value: ThemeMode.dark,
                        groupValue: currentMode,
                        onChanged: (value) =>
                            context.read<ThemeCubit>().changeTheme(value!),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(height: 48),

          // --- Logout Section --- //
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Iconsax.logout),
            label: const Text('Logout'),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
          ),
        ],
      ),
    );
  }
}
