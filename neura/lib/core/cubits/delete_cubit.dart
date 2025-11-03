import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/note_repository.dart';

part 'delete_state.dart';

class DeleteCubit extends Cubit<DeleteState> {
  final NoteRepository _noteRepository;

  DeleteCubit({required NoteRepository noteRepository})
    : _noteRepository = noteRepository,
      super(DeleteInitial());

  Future<void> deleteNote(int noteId) async {
    emit(DeleteInProgress());
    try {
      await _noteRepository.deleteNote(id: noteId);
      emit(DeleteSuccess());
    } catch (e) {
      emit(DeleteFailure(e.toString()));
    }
  }
}
