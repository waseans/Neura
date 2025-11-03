import '../../data/models/note_model.dart';

/// The abstract contract for a repository that handles text note creation.
abstract class TextNoteRepository {
  /// Creates a new text-based note on the backend and returns the full note object.
  Future<NoteModel> createTextNote({
    required String title,
    required String content,
  });
}
