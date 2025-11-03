// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NoteModel _$NoteModelFromJson(Map<String, dynamic> json) => NoteModel(
  id: (json['id'] as num).toInt(),
  user: json['user'] as String,
  title: json['title'] as String,
  thumbnail: json['thumbnail'] as String?,
  dateCreated: DateTime.parse(json['date_created'] as String),
  lastUpdated: DateTime.parse(json['last_updated'] as String),
  rawTranscription: json['raw_transcription'] as String?,
  cleanedTranscription: json['cleaned_transcription'] as String?,
  keywords: (json['keywords'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  smartSummary: json['smart_summary'] as String?,
  relatedYoutubeVideos: (json['related_youtube_videos'] as List<dynamic>?)
      ?.map((e) => Map<String, String>.from(e as Map))
      .toList(),
  relatedLinks: (json['related_links'] as List<dynamic>?)
      ?.map((e) => Map<String, String>.from(e as Map))
      .toList(),
  importantDates: (json['important_dates'] as List<dynamic>?)
      ?.map((e) => Map<String, String>.from(e as Map))
      .toList(),
  remainders: (json['remainders'] as List<dynamic>?)
      ?.map((e) => Map<String, String>.from(e as Map))
      .toList(),
  tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
  audioFile: json['audio_file'] as String?,
  imagesInNote: (json['images_in_note'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  sourceLanguage: json['source_language'] as String?,
  transcriptionMethod: json['transcription_method'] as String?,
  priority: (json['priority'] as num?)?.toInt(),
  status: json['status'] as String,
  sharedWith: (json['shared_with'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  isDownloadable: json['is_downloadable'] as bool,
  noteFormat: json['note_format'] as String?,
  wordCount: (json['word_count'] as num?)?.toInt(),
  readingTime: json['reading_time'] as String?,
  versionHistory: json['version_history'] as List<dynamic>?,
  isPublic: json['is_public'] as bool? ?? false,
  publicTags: (json['public_tags'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  publicDescription: json['public_description'] as String?,
  publicDate: json['public_date'] == null
      ? null
      : DateTime.parse(json['public_date'] as String),
);

Map<String, dynamic> _$NoteModelToJson(NoteModel instance) => <String, dynamic>{
  'id': instance.id,
  'user': instance.user,
  'title': instance.title,
  'thumbnail': instance.thumbnail,
  'date_created': instance.dateCreated.toIso8601String(),
  'last_updated': instance.lastUpdated.toIso8601String(),
  'raw_transcription': instance.rawTranscription,
  'cleaned_transcription': instance.cleanedTranscription,
  'keywords': instance.keywords,
  'smart_summary': instance.smartSummary,
  'related_youtube_videos': instance.relatedYoutubeVideos,
  'related_links': instance.relatedLinks,
  'important_dates': instance.importantDates,
  'remainders': instance.remainders,
  'tags': instance.tags,
  'audio_file': instance.audioFile,
  'images_in_note': instance.imagesInNote,
  'source_language': instance.sourceLanguage,
  'transcription_method': instance.transcriptionMethod,
  'priority': instance.priority,
  'status': instance.status,
  'shared_with': instance.sharedWith,
  'is_downloadable': instance.isDownloadable,
  'note_format': instance.noteFormat,
  'word_count': instance.wordCount,
  'reading_time': instance.readingTime,
  'version_history': instance.versionHistory,
  'is_public': instance.isPublic,
  'public_tags': instance.publicTags,
  'public_description': instance.publicDescription,
  'public_date': instance.publicDate?.toIso8601String(),
};
