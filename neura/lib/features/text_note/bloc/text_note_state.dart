part of 'text_note_bloc.dart';

enum FormStatus { initial, inProgress, success, failure }

class TextNoteState extends Equatable {
  final String content;
  final List<PlatformFile> attachedFiles;
  final FormStatus status;
  final NoteModel? savedNote;
  final String? error;

  const TextNoteState({
    this.content = '',
    this.attachedFiles = const [],
    this.status = FormStatus.initial,
    this.savedNote,
    this.error,
  });

  TextNoteState copyWith({
    String? content,
    List<PlatformFile>? attachedFiles,
    FormStatus? status,
    NoteModel? savedNote,
    String? error,
  }) {
    return TextNoteState(
      content: content ?? this.content,
      attachedFiles: attachedFiles ?? this.attachedFiles,
      status: status ?? this.status,
      savedNote: savedNote ?? this.savedNote,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [content, attachedFiles, status, savedNote, error];
}
