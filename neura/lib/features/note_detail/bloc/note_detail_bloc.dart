import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/models/note_model.dart';
import '../../../domain/repositories/note_repository.dart';

part 'note_detail_event.dart';
part 'note_detail_state.dart';

class NoteDetailBloc extends Bloc<NoteDetailEvent, NoteDetailState> {
  final NoteRepository _noteRepository;

  /// The constructor is now flexible.
  /// If an 'initialNote' is provided, it starts in the success state.
  /// Otherwise, it starts in the initial state, ready to fetch data.
  NoteDetailBloc({
    required NoteRepository noteRepository,
    NoteModel? initialNote,
  }) : _noteRepository = noteRepository,
       super(
         initialNote != null
             ? NoteDetailLoadSuccess(note: initialNote)
             : NoteDetailInitial(),
       ) {
    on<NoteDetailFetched>(_onNoteDetailFetched);
  }

  Future<void> _onNoteDetailFetched(
    NoteDetailFetched event,
    Emitter<NoteDetailState> emit,
  ) async {
    // This logic only runs if no initial note was provided.
    emit(NoteDetailLoadInProgress());
    try {
      final note = await _noteRepository.getNoteById(event.noteId);
      emit(NoteDetailLoadSuccess(note: note));
    } catch (e) {
      emit(NoteDetailLoadFailure(error: e.toString()));
    }
  }
}
