import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/note_repository.dart';

part 'share_state.dart';

/// A simple Cubit to manage the state of the note sharing action.
class ShareCubit extends Cubit<ShareState> {
  final NoteRepository _noteRepository;

  ShareCubit({required NoteRepository noteRepository})
      : _noteRepository = noteRepository,
        super(ShareInitial());

  /// Shares a note with a list of users.
  Future<void> shareNote({
    required int noteId,
    required List<String> usernames,
  }) async {
    if (usernames.isEmpty || (usernames.length == 1 && usernames.first.isEmpty)) {
      return;
    }

    emit(ShareInProgress());
    try {
      // ✨ FIX: Changed parameter from 'noteId' to 'id' to match the repository contract.
      await _noteRepository.shareNote(id: noteId, usernames: usernames);
      emit(ShareSuccess());
    } catch (e) {
      emit(ShareFailure(e.toString()));
    }
  }
}