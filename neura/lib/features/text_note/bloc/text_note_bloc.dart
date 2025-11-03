import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/note_model.dart';
import '../../../data/models/recording_model.dart';
import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';

part 'text_note_event.dart';
part 'text_note_state.dart';

class TextNoteBloc extends Bloc<TextNoteEvent, TextNoteState> {
  final NoteRepository _noteRepository;
  final CaptureRepository _captureRepository;

  TextNoteBloc({
    required NoteRepository noteRepository,
    required CaptureRepository captureRepository,
  }) : _noteRepository = noteRepository,
       _captureRepository = captureRepository,
       super(const TextNoteState()) {
    on<TextNoteContentChanged>(_onContentChanged);
    on<TextNoteFilesAttached>(_onFilesAttached);
    on<TextNoteFileRemoved>(_onFileRemoved);
    on<TextNoteSaved>(_onNoteSaved);
  }

  void _onContentChanged(
    TextNoteContentChanged event,
    Emitter<TextNoteState> emit,
  ) {
    emit(state.copyWith(content: event.content));
  }

  void _onFilesAttached(
    TextNoteFilesAttached event,
    Emitter<TextNoteState> emit,
  ) {
    final updatedFiles = List<PlatformFile>.from(state.attachedFiles)
      ..addAll(event.files);
    emit(state.copyWith(attachedFiles: updatedFiles));
  }

  void _onFileRemoved(TextNoteFileRemoved event, Emitter<TextNoteState> emit) {
    final updatedFiles = List<PlatformFile>.from(state.attachedFiles)
      ..remove(event.file);
    emit(state.copyWith(attachedFiles: updatedFiles));
  }

  Future<void> _onNoteSaved(
    TextNoteSaved event,
    Emitter<TextNoteState> emit,
  ) async {
    if (state.content.trim().isEmpty) return;
    emit(state.copyWith(status: FormStatus.inProgress));

    try {
      final title = state.content.trim().split('\n').first;
      final newNote = await _noteRepository.createManualNote(
        title: title.isNotEmpty ? title : 'Untitled Note',
        content: state.content,
      );

      final newLocalRecord = RecordingModel(
        id: const Uuid().v4(),
        userTitle: newNote.title,
        filePath: 'text://${newNote.rawTranscription}',
        createdAt: newNote.dateCreated,
        status: RecordingStatus.processed,
        remoteId: newNote.id,
      );

      await _captureRepository.saveRecording(newLocalRecord);

      emit(state.copyWith(status: FormStatus.success, savedNote: newNote));
    } catch (e) {
      emit(state.copyWith(status: FormStatus.failure, error: e.toString()));
    }
  }
}
