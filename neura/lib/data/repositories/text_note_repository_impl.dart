import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/api/api_client.dart';
import '../../domain/repositories/text_note_repository.dart';
import '../models/note_model.dart';

/// The concrete implementation of the [TextNoteRepository].
class TextNoteRepositoryImpl implements TextNoteRepository {
  final Dio _dio;

  // This repository uses the globally configured Dio instance via ApiClient.
  TextNoteRepositoryImpl({required Dio dio}) : _dio = dio;

  @override
  Future<NoteModel> createTextNote({
    required String title,
    required String content,
  }) async {
    try {
      // Use the correct endpoint for manual/text note creation.
      final response = await _dio.post(
        'http://10.225.60.15:8000/api/notes/create/', // Updated endpoint
        data: {
          'title': title,
          'raw_transcription': content,
          'tags': ['text-note'],
        },
      );
      // Notify listeners that the list of notes has changed.
      // This is now handled by the NoteRepository's reactive stream,
      // which the HomeBloc listens to. We just need to make sure the NoteRepository
      // that the HomeBloc uses gets notified. We'll handle this with a callback.
      return NoteModel.fromJson(response.data);
    } catch (e) {
      print('Error creating text note: $e');
      rethrow;
    }
  }
}
