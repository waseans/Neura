import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';
import '../bloc/home_bloc.dart';
import 'home_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(
        noteRepository: context.read<NoteRepository>(),
        captureRepository: context.read<CaptureRepository>(),
      )..add(HomeNotesFetched()),
      child: const HomeView(),
    );
  }
}
