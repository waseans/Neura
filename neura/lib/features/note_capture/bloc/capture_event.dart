part of 'capture_bloc.dart';

abstract class CaptureEvent extends Equatable {
  const CaptureEvent();
  @override
  List<Object> get props => [];
}

/// Fetches the list of recent recordings from the local database.
class CaptureRecentRecordingsFetched extends CaptureEvent {}

/// Starts a new audio recording session.
class CaptureRecordingStarted extends CaptureEvent {}

/// Stops the current audio recording session.
class CaptureRecordingStopped extends CaptureEvent {}

/// Saves a newly recorded audio file locally with a 'pending' status.
class CaptureRecordingSaved extends CaptureEvent {
  final String userTitle;
  final String filePath;
  const CaptureRecordingSaved({
    required this.userTitle,
    required this.filePath,
  });
  @override
  List<Object> get props => [userTitle, filePath];
}

/// Triggers the upload of a specific, locally saved recording from the list.
class CaptureUploadRecordingRequested extends CaptureEvent {
  final RecordingModel recording;
  const CaptureUploadRecordingRequested({required this.recording});
  @override
  List<Object> get props => [recording];
}

/// Triggers the upload of a file chosen from the device's file picker.
class CaptureFileUploaded extends CaptureEvent {
  final PlatformFile file;
  final String userTitle;
  const CaptureFileUploaded({required this.file, required this.userTitle});
  @override
  List<Object> get props => [file, userTitle];
}

/// Deletes a specific recording from the local database.
class CaptureRecordingDeleted extends CaptureEvent {
  final String recordingId;
  const CaptureRecordingDeleted({required this.recordingId});
  @override
  List<Object> get props => [recordingId];
}
