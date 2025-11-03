part of 'note_detail_bloc.dart';

abstract class NoteDetailEvent extends Equatable {
  const NoteDetailEvent();
  @override
  List<Object> get props => [];
}

/// Event to fetch the details of a specific note by its ID.
class NoteDetailFetched extends NoteDetailEvent {
  final int noteId;
  const NoteDetailFetched({required this.noteId});
  @override
  List<Object> get props => [noteId];
}
