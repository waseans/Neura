part of 'text_note_bloc.dart';

abstract class TextNoteEvent extends Equatable {
  const TextNoteEvent();
  @override
  List<Object> get props => [];
}

class TextNoteContentChanged extends TextNoteEvent {
  final String content;
  const TextNoteContentChanged(this.content);
  @override
  List<Object> get props => [content];
}

class TextNoteFilesAttached extends TextNoteEvent {
  final List<PlatformFile> files;
  const TextNoteFilesAttached(this.files);
  @override
  List<Object> get props => [files];
}

class TextNoteFileRemoved extends TextNoteEvent {
  final PlatformFile file;
  const TextNoteFileRemoved(this.file);
  @override
  List<Object> get props => [file];
}

class TextNoteSaved extends TextNoteEvent {}
