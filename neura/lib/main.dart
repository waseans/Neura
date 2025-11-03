import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';

import 'core/cubits/theme_cubit.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local/database_helper.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/capture_repository_impl.dart';
import 'data/repositories/note_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/capture_repository.dart';
import 'domain/repositories/note_repository.dart';
import 'features/navigation/view/main_navigation_page.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/view/login_page.dart';

void main() {
  runApp(const MyApp());
}

/// The root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CaptureRepository>(
          create: (context) =>
              CaptureRepositoryImpl(dbHelper: DatabaseHelper()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            dio: Dio(),
            secureStorage: const FlutterSecureStorage(),
          ),
        ),
        RepositoryProvider<NoteRepository>(
          create: (context) => NoteRepositoryImpl(
            dio: Dio(),
            secureStorage: const FlutterSecureStorage(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>()),
          ),
          BlocProvider(create: (context) => ThemeCubit()),
        ],
        child: const AppView(),
      ),
    );
  }
}

/// Builds the MaterialApp and sets initial route to SplashScreen
class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          title: 'Neura',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}

/// Splash screen with typewriter animation
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  String fullText = "Neura";
  String displayedText = "";
  int _charIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTypewriter();
    _navigateNext();
  }

  void _startTypewriter() {
    Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (_charIndex < fullText.length) {
        setState(() {
          displayedText += fullText[_charIndex];
          _charIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _navigateNext() {
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) {
            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state.status == AuthStatus.authenticated) {
                  return const MainNavigationPage();
                } else {
                  return const LoginPage();
                }
              },
            );
          },
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.hub, // Neural network-like symbol
              size: 80,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 20),
            Text(
              displayedText,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                fontFamily: 'RobotoMono', // gives typewriter feel
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
