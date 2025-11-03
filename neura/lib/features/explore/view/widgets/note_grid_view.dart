import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../bloc/explore_bloc.dart';
import 'note_grid_item.dart';

class NoteGridView extends StatelessWidget {
  const NoteGridView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExploreBloc, ExploreState>(
      builder: (context, state) {
        if (state.status == ExploreStatus.loading &&
            state.publicNotes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ExploreStatus.failure) {
          return Center(child: Text('Error: ${state.error}'));
        }
        if (state.publicNotes.isEmpty) {
          return const Center(child: Text('No notes found.'));
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<ExploreBloc>().add(ExploreNotesFetched());
          },
          child: MasonryGridView.count(
            padding: const EdgeInsets.all(8.0),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            itemCount: state.publicNotes.length,
            itemBuilder: (context, index) {
              final note = state.publicNotes[index];
              return NoteGridItem(note: note);
            },
          ),
        );
      },
    );
  }
}
