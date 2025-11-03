import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/models/note_model.dart';
import '../../../data/models/recording_model.dart';
import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final NoteRepository _noteRepository;
  final CaptureRepository _captureRepository;
  late final StreamSubscription<void> _notesChangedSubscription;

  HomeBloc({
    required NoteRepository noteRepository,
    required CaptureRepository captureRepository,
  })  : _noteRepository = noteRepository,
        _captureRepository = captureRepository,
        super(HomeInitial()) {
    on<HomeNotesFetched>(_onNotesFetched);

    // Listens for changes from the NoteRepository and automatically refreshes.
    _notesChangedSubscription = _noteRepository.notesChangedStream.listen((_) {
      add(HomeNotesFetched());
    });
  }

  @override
  Future<void> close() {
    _notesChangedSubscription.cancel();
    _noteRepository.dispose();
    return super.close();
  }

  /// This handler fetches from both remote and local sources, then merges and sorts the data.
  Future<void> _onNotesFetched(
    HomeNotesFetched event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoadInProgress());
    try {
      // Fetch from both repositories in parallel for better performance.
      final results = await Future.wait([
        _noteRepository.getAllNotes(),
        _captureRepository.getRecentRecordings(),
      ]);

      final remoteNotes = results[0] as List<NoteModel>;
      final localRecordings = results[1] as List<RecordingModel>;

      // Filter for local records that are processed AND have a remote ID, then convert them.
      final localProcessedNotes = localRecordings
          .where((rec) => rec.status == RecordingStatus.processed && rec.remoteId != null)
          .map((rec) => _convertRecordingToNote(rec))
          .toList();
      
      // Merge the two lists using a Set to handle any potential duplicates.
      final allNotes = {...remoteNotes, ...localProcessedNotes}.toList();
      
      // Sort the final list by date, with the newest notes first.
      allNotes.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));

      emit(HomeLoadSuccess(allNotes));
    } catch (e) {
      emit(HomeLoadFailure('Failed to fetch notes: ${e.toString()}'));
    }
  }

  /// ✨ This helper method is now fully updated to match the final NoteModel.
  NoteModel _convertRecordingToNote(RecordingModel recording) {
    final bool isTextNote = recording.filePath.startsWith('text://');
    final String content = isTextNote
        ? recording.filePath.replaceFirst('text://', '')
        : 'Audio recording content.';

    // This constructor call now matches the final NoteModel perfectly.
    return NoteModel(
      id: recording.remoteId!, // Use the real backend ID
      user: 'local_user', // Placeholder
      title: recording.userTitle,
      dateCreated: recording.createdAt,
      lastUpdated: recording.createdAt,
      rawTranscription: content,
      status: recording.status.name,
      tags: [isTextNote ? 'text' : 'audio', 'local'],
      isPublic: false,
      sharedWith: [],
      isDownloadable: false,
      noteFormat: isTextNote ? 'text' : 'audio',
    );
  }
}