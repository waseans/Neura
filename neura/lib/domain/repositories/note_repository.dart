import 'package:file_picker/file_picker.dart';
import '../../data/models/note_model.dart';

/// The abstract contract for a repository that handles all REMOTE note operations.
abstract class NoteRepository {
  /// A stream that fires an event when notes on the server change.
  Stream<void> get notesChangedStream;

  /// Cleans up resources, primarily the stream controller.
  void dispose();

  /// Fetches the list of all notes for the authenticated user.
  Future<List<NoteModel>> getAllNotes();

  /// Fetches a single, detailed note by its ID.
  Future<NoteModel> getNoteById(int id);

  /// Fetches the list of all public notes for the explore feed.
  Future<List<NoteModel>> getExploreNotes({String? query});

  /// Creates a new text-based note on the backend.
  Future<NoteModel> createManualNote({
    required String title,
    required String content,
  });

  /// Uploads a recording from a given file path.
  Future<NoteModel> uploadRecordingFromPath({
    required String filePath,
    required String userTitle,
  });

  /// Uploads a recording from a file picker result.
  Future<NoteModel> uploadRecordingFromFile({
    required PlatformFile file,
    required String userTitle,
  });

  /// Publishes a note to make it public.
  Future<void> publishNote({required int id});

  /// Shares a note with a list of other users.
  Future<NoteModel> shareNote({
    required int id,
    required List<String> usernames,
  });
  Future<void> deleteNote({required int id});
}
