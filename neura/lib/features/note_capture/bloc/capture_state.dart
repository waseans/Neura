part of 'capture_bloc.dart';

enum CaptureStatus {
  initial,
  loading,
  success,
  failure,
  recordingInProgress,
  recordingStopped,
  uploading,
}

class CaptureState extends Equatable {
  final CaptureStatus status;
  final List<RecordingModel> recentRecordings;
  final String? error;
  final String? finishedRecordingPath;

  const CaptureState({
    this.status = CaptureStatus.initial,
    this.recentRecordings = const [],
    this.error,
    this.finishedRecordingPath,
  });

  CaptureState copyWith({
    CaptureStatus? status,
    List<RecordingModel>? recentRecordings,
    String? error,
    // Allows explicitly setting finishedRecordingPath to null
    Object? finishedRecordingPath,
  }) {
    return CaptureState(
      status: status ?? this.status,
      recentRecordings: recentRecordings ?? this.recentRecordings,
      error: error ?? this.error,
      finishedRecordingPath: finishedRecordingPath == null
          ? this.finishedRecordingPath
          : finishedRecordingPath as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    recentRecordings,
    error,
    finishedRecordingPath,
  ];
}
