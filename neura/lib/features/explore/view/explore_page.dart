import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/note_repository.dart';
import '../bloc/explore_bloc.dart';
import 'explore_view.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ExploreBloc(noteRepository: context.read<NoteRepository>())
            ..add(ExploreNotesFetched()),
      child: const ExploreView(),
    );
  }
}
