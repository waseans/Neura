import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'note_model.g.dart';

@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class NoteModel extends Equatable {
  final int id;
  final String user;
  final String title;
  final String? thumbnail;
  final DateTime dateCreated;
  final DateTime lastUpdated;
  final String? rawTranscription;
  final String? cleanedTranscription;
  final List<String>? keywords;
  @JsonKey(name: 'smart_summary')
  final String? smartSummary;
  final List<Map<String, String>>? relatedYoutubeVideos;
  final List<Map<String, String>>? relatedLinks;
  final List<Map<String, String>>? importantDates;
  final List<Map<String, String>>? remainders;
  final List<String>? tags;
  final String? audioFile;
  final List<String>? imagesInNote;
  final String? sourceLanguage;
  final String? transcriptionMethod;
  final int? priority;
  final String status;
  final List<String> sharedWith;
  final bool isDownloadable;
  final String? noteFormat;
  final int? wordCount;
  // ✨ FIX: Changed the type from int? to String?
  final String? readingTime;
  // ✨ FIX: Changed the type from bool? to List<dynamic>?
  final List<dynamic>? versionHistory;
  @JsonKey(defaultValue: false)
  final bool isPublic;
  final List<String>? publicTags;
  final String? publicDescription;
  final DateTime? publicDate;

  const NoteModel({
    required this.id,
    required this.user,
    required this.title,
    this.thumbnail,
    required this.dateCreated,
    required this.lastUpdated,
    this.rawTranscription,
    this.cleanedTranscription,
    this.keywords,
    this.smartSummary,
    this.relatedYoutubeVideos,
    this.relatedLinks,
    this.importantDates,
    this.remainders,
    this.tags,
    this.audioFile,
    this.imagesInNote,
    this.sourceLanguage,
    this.transcriptionMethod,
    this.priority,
    required this.status,
    required this.sharedWith,
    required this.isDownloadable,
    this.noteFormat,
    this.wordCount,
    this.readingTime, // ✨ FIX
    this.versionHistory, // ✨ FIX
    required this.isPublic,
    this.publicTags,
    this.publicDescription,
    this.publicDate,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) =>
      _$NoteModelFromJson(json);
  Map<String, dynamic> toJson() => _$NoteModelToJson(this);

  @override
  List<Object?> get props => [
    id, user, title, thumbnail, dateCreated, lastUpdated, rawTranscription,
    cleanedTranscription, keywords, smartSummary, relatedYoutubeVideos,
    relatedLinks, importantDates, remainders, tags, audioFile, imagesInNote,
    sourceLanguage, transcriptionMethod, priority, status, sharedWith,
    isDownloadable, noteFormat, wordCount, readingTime, versionHistory, // ✨ FIX
    isPublic, publicTags, publicDescription, publicDate,
  ];
}
