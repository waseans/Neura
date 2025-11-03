import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/note_repository.dart';

part 'publish_state.dart';

/// A simple Cubit to manage the state of the note publishing action.
class PublishCubit extends Cubit<PublishState> {
  final NoteRepository _noteRepository;

  PublishCubit({required NoteRepository noteRepository})
    : _noteRepository = noteRepository,
      super(PublishInitial());

  /// Publishes a note with the given ID.
  // ✨ FIX: Changed the parameter to be named for clarity and consistency.
  Future<void> publishNote({required int noteId}) async {
    emit(PublishInProgress());
    try {
      // ✨ FIX: Changed parameter from 'noteId' to 'id' to match the repository contract.
      await _noteRepository.publishNote(id: noteId);
      emit(PublishSuccess());
    } catch (e) {
      emit(PublishFailure(e.toString()));
    }
  }
}
