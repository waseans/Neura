import '../../data/models/recording_model.dart';

abstract class CaptureRepository {
  Future<List<RecordingModel>> getRecentRecordings();
  Future<void> saveRecording(RecordingModel recording);
  Future<void> deleteRecording(String id);
  Future<void> updateRecording(RecordingModel recording);
}
