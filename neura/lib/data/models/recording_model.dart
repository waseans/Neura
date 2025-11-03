import 'package:equatable/equatable.dart';

enum RecordingStatus { pending, processing, processed, failed }

class RecordingModel extends Equatable {
  final String id;
  final String userTitle;
  final String filePath;
  final DateTime createdAt;
  final RecordingStatus status;
  final int? remoteId;

  const RecordingModel({
    required this.id,
    required this.userTitle,
    required this.filePath,
    required this.createdAt,
    required this.status,
    this.remoteId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userTitle': userTitle,
      'filePath': filePath,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
      'remoteId': remoteId,
    };
  }

  factory RecordingModel.fromMap(Map<String, dynamic> map) {
    return RecordingModel(
      id: map['id'] as String,
      userTitle: map['userTitle'] as String,
      filePath: map['filePath'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      status: RecordingStatus.values.firstWhere((e) => e.name == map['status']),
      remoteId: map['remoteId'] as int?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userTitle,
    filePath,
    createdAt,
    status,
    remoteId,
  ];
}
