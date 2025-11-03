import 'dart:async';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/recording_model.dart';
import '../../../domain/repositories/capture_repository.dart';
import '../../../domain/repositories/note_repository.dart';

part 'capture_event.dart';
part 'capture_state.dart';

class CaptureBloc extends Bloc<CaptureEvent, CaptureState> {
  final CaptureRepository _captureRepository;
  final NoteRepository _noteRepository;
  RecorderController? recorderController;

  CaptureBloc({
    required CaptureRepository captureRepository,
    required NoteRepository noteRepository,
  }) : _captureRepository = captureRepository,
       _noteRepository = noteRepository,
       super(const CaptureState()) {
    _initialize();
    on<CaptureRecentRecordingsFetched>(_onRecentRecordingsFetched);
    on<CaptureRecordingStarted>(_onRecordingStarted);
    on<CaptureRecordingStopped>(_onRecordingStopped);
    on<CaptureRecordingSaved>(_onRecordingSaved);
    on<CaptureUploadRecordingRequested>(_onUploadRecordingRequested);
    on<CaptureFileUploaded>(_onFileUploaded);
    on<CaptureRecordingDeleted>(_onRecordingDeleted);
  }

  void _initialize() {
    if (!kIsWeb) {
      recorderController = RecorderController()
        ..androidEncoder = AndroidEncoder.aac
        ..androidOutputFormat = AndroidOutputFormat.mpeg4
        ..iosEncoder = IosEncoder.kAudioFormatMPEG4AAC
        ..sampleRate = 44100;
    }
  }

  @override
  Future<void> close() {
    recorderController?.dispose();
    return super.close();
  }

  Future<void> _onRecentRecordingsFetched(
    CaptureRecentRecordingsFetched event,
    Emitter<CaptureState> emit,
  ) async {
    if (state.status == CaptureStatus.initial) {
      emit(state.copyWith(status: CaptureStatus.loading));
    }
    try {
      final recordings = await _captureRepository.getRecentRecordings();
      emit(
        state.copyWith(
          status: CaptureStatus.success,
          recentRecordings: recordings,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CaptureStatus.failure, error: e.toString()));
    }
  }

  /// ✨ IMPLEMENTED: Starts the audio recording session.
  Future<void> _onRecordingStarted(
    CaptureRecordingStarted event,
    Emitter<CaptureState> emit,
  ) async {
    if (recorderController == null) {
      emit(
        state.copyWith(
          status: CaptureStatus.failure,
          error: 'Recording not supported on this platform.',
        ),
      );
      return;
    }
    try {
      final path = !kIsWeb ? await _getRecordingPath() : null;
      await recorderController!.record(path: path);
      emit(state.copyWith(status: CaptureStatus.recordingInProgress));
    } catch (e) {
      emit(
        state.copyWith(
          status: CaptureStatus.failure,
          error: 'Failed to start recording: ${e.toString()}',
        ),
      );
    }
  }

  /// ✨ IMPLEMENTED: Stops the current audio recording session.
  Future<void> _onRecordingStopped(
    CaptureRecordingStopped event,
    Emitter<CaptureState> emit,
  ) async {
    if (recorderController == null) return;
    final path = await recorderController!.stop();
    emit(
      state.copyWith(
        status: CaptureStatus.recordingStopped,
        finishedRecordingPath: path,
      ),
    );
  }

  /// Saves a newly recorded audio file locally with a 'pending' status.
  Future<void> _onRecordingSaved(
    CaptureRecordingSaved event,
    Emitter<CaptureState> emit,
  ) async {
    final newRecording = RecordingModel(
      id: const Uuid().v4(),
      userTitle: event.userTitle,
      filePath: event.filePath,
      createdAt: DateTime.now(),
      status: RecordingStatus.pending,
    );
    try {
      await _captureRepository.saveRecording(newRecording);
      add(CaptureRecentRecordingsFetched());
    } catch (e) {
      emit(state.copyWith(status: CaptureStatus.failure, error: e.toString()));
    }
  }

  /// Manages the upload for an existing local recording.
  Future<void> _onUploadRecordingRequested(
    CaptureUploadRecordingRequested event,
    Emitter<CaptureState> emit,
  ) async {
    var recordToUpdate = RecordingModel(
      id: event.recording.id,
      userTitle: event.recording.userTitle,
      filePath: event.recording.filePath,
      createdAt: event.recording.createdAt,
      status: RecordingStatus.processing,
      remoteId: event.recording.remoteId,
    );
    await _captureRepository.updateRecording(recordToUpdate);
    add(CaptureRecentRecordingsFetched());

    try {
      final processedNote = await _noteRepository.uploadRecordingFromPath(
        filePath: event.recording.filePath,
        userTitle: event.recording.userTitle,
      );
      recordToUpdate = RecordingModel(
        id: event.recording.id,
        userTitle: processedNote.title,
        filePath: event.recording.filePath,
        createdAt: event.recording.createdAt,
        status: RecordingStatus.processed,
        remoteId: processedNote.id,
      );
    } catch (e) {
      recordToUpdate = RecordingModel(
        id: event.recording.id,
        userTitle: event.recording.userTitle,
        filePath: event.recording.filePath,
        createdAt: event.recording.createdAt,
        status: RecordingStatus.failed,
        remoteId: event.recording.remoteId,
      );
    } finally {
      await _captureRepository.updateRecording(recordToUpdate);
      add(CaptureRecentRecordingsFetched());
    }
  }

  /// ✨ IMPLEMENTED: Handles a direct file upload from the file picker.
  Future<void> _onFileUploaded(
    CaptureFileUploaded event,
    Emitter<CaptureState> emit,
  ) async {
    emit(state.copyWith(status: CaptureStatus.uploading));
    try {
      final processedNote = await _noteRepository.uploadRecordingFromFile(
        file: event.file,
        userTitle: event.userTitle,
      );
      final newLocalRecord = RecordingModel(
        id: const Uuid().v4(),
        userTitle: processedNote.title,
        filePath: event.file.path!,
        createdAt: DateTime.now(),
        status: RecordingStatus.processed,
        remoteId: processedNote.id,
      );
      await _captureRepository.saveRecording(newLocalRecord);
      add(CaptureRecentRecordingsFetched());
    } catch (e) {
      emit(state.copyWith(status: CaptureStatus.failure, error: e.toString()));
    }
  }

  /// ✨ IMPLEMENTED: Deletes a recording from the local database.
  Future<void> _onRecordingDeleted(
    CaptureRecordingDeleted event,
    Emitter<CaptureState> emit,
  ) async {
    try {
      await _captureRepository.deleteRecording(event.recordingId);
      add(CaptureRecentRecordingsFetched());
    } catch (e) {
      emit(state.copyWith(status: CaptureStatus.failure, error: e.toString()));
    }
  }

  /// A helper method to generate a unique file path for a new recording.
  Future<String> _getRecordingPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }
}
