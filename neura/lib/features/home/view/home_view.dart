import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/home_bloc.dart';
import 'widgets/note_list_item.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Notes',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoadInProgress || state is HomeInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HomeLoadFailure) {
            return Center(child: Text('Failed to load notes.\n${state.error}'));
          }
          if (state is HomeLoadSuccess) {
            if (state.notes.isEmpty) {
              return const Center(child: Text('No notes yet. Create one!'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: state.notes.length,
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return NoteListItem(note: note);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
