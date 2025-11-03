import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:neura/data/models/note_model.dart';
import 'package:neura/data/repositories/note_repository_impl.dart';

import '../bloc/note_detail_bloc.dart';
import 'note_detail_view.dart';

/// Provides the [NoteDetailBloc] to the [NoteDetailView].
/// It is flexible and can be created with either a noteId (to fetch)
/// or a pre-loaded note object.
class NoteDetailPage extends StatelessWidget {
  final int? noteId;
  final NoteModel? note;

  const NoteDetailPage({super.key, this.noteId, this.note})
    : assert(
        noteId != null || note != null,
        'Either noteId or note must be provided',
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final bloc = NoteDetailBloc(
          noteRepository: NoteRepositoryImpl(
            dio: Dio(),
            secureStorage: const FlutterSecureStorage(),
          ),
          initialNote: note, // Pass the pre-loaded note if it exists
        );
        // If we only have an ID and no pre-loaded note, dispatch the fetch event.
        if (note == null) {
          bloc.add(NoteDetailFetched(noteId: noteId!));
        }
        return bloc;
      },
      child: const NoteDetailView(),
    );
  }
}
