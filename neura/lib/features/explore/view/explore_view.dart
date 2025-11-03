import 'package:flutter/material.dart';
import 'widgets/explore_search_bar.dart';
import 'widgets/note_grid_view.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: ExploreSearchBar(), body: NoteGridView());
  }
}
