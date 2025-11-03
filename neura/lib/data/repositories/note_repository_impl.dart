import 'dart:async';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

/// The concrete implementation of the [NoteRepository].
/// This class handles all remote API communication for notes.
class NoteRepositoryImpl implements NoteRepository {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final _notesChangedController = StreamController<void>.broadcast();

  NoteRepositoryImpl({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  }) : _dio = dio,
       _secureStorage = secureStorage {
    // Set the base URL once for all requests in this repository.
    _dio.options.baseUrl = 'http://10.225.60.15:8000'; // Your PC's Wi-Fi IP

    // Use an Interceptor to automatically add the auth token to every request.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: 'access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  @override
  Stream<void> get notesChangedStream => _notesChangedController.stream;

  @override
  void dispose() => _notesChangedController.close();

  @override
  Future<List<NoteModel>> getAllNotes() async {
    try {
      final response = await _dio.get('/api/notes/');
      final List<dynamic> remoteData = response.data;

      // --- ✨ NEW: Debugging loop to find the bad data ---
      final List<NoteModel> remoteNotes = [];
      for (var json in remoteData) {
        try {
          remoteNotes.add(NoteModel.fromJson(json));
        } catch (e) {
          // This will print the exact JSON object from your backend that is causing the crash.
          print('----------- FAILED TO PARSE NOTE -----------');
          print(json);
          print('ERROR: $e');
          print('------------------------------------------');
        }
      }

      remoteNotes.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));
      return remoteNotes;
    } catch (e) {
      print('Error fetching all notes: $e');
      rethrow;
    }
  }

  @override
  Future<NoteModel> getNoteById(int noteId) async {
    try {
      final response = await _dio.get('/api/notes/$noteId/');
      return NoteModel.fromJson(response.data);
    } catch (e) {
      print('Error fetching note by ID: $e');
      rethrow;
    }
  }

  @override
  Future<NoteModel> createManualNote({
    required String title,
    required String content,
  }) async {
    try {
      // ✨ FIX: Using the correct '/notes/create/' endpoint.
      final response = await _dio.post(
        '/api/notes/create/',
        data: {
          'title': title,
          'raw_transcription': content,
          'tags': ['text-note'],
        },
      );
      _notesChangedController.add(null); // Notify listeners of a new note
      return NoteModel.fromJson(response.data);
    } catch (e) {
      print('Error creating text note: $e');
      rethrow;
    }
  }

  @override
  Future<NoteModel> uploadRecordingFromPath({
    required String filePath,
    required String userTitle,
  }) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'audio_file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
    try {
      final response = await _dio.post('/api/notes/upload/', data: formData);
      _notesChangedController.add(null);
      return NoteModel.fromJson(response.data);
    } catch (e) {
      print('Error uploading recording from path: $e');
      rethrow;
    }
  }

  @override
  Future<NoteModel> uploadRecordingFromFile({
    required PlatformFile file,
    required String userTitle,
  }) async {
    if (file.path == null) throw Exception("File path is not available.");
    return uploadRecordingFromPath(filePath: file.path!, userTitle: userTitle);
  }

  @override
  Future<List<NoteModel>> getExploreNotes({String? query}) async {
    try {
      final response = await _dio.get(
        '/api/explore/',
        queryParameters: query != null && query.isNotEmpty
            ? {'search': query}
            : null,
      );
      final List<dynamic> jsonData = response.data;
      return jsonData.map((json) => NoteModel.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching explore feed: $e');
      rethrow;
    }
  }

  @override
  Future<void> publishNote({required int id}) async {
    try {
      await _dio.patch('/api/notes/$id/publish/', data: {'is_public': true});
      _notesChangedController.add(null);
    } catch (e) {
      rethrow;
    }
  }

  /// ✨ FIX: Changed parameter from 'noteId' to 'id' to match the contract.
  @override
  Future<NoteModel> shareNote({
    required int id,
    required List<String> usernames,
  }) async {
    try {
      final response = await _dio.post(
        '/api/notes/$id/share/',
        data: {'shared_with': usernames},
      );
      _notesChangedController.add(null);
      return NoteModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteNote({required int id}) async {
    try {
      // Make a DELETE request to the detail endpoint.
      await _dio.delete('/api/notes/$id/');
      // Notify listeners that the list of notes has changed.
      _notesChangedController.add(null);
    } catch (e) {
      print('Error deleting note: $e');
      rethrow;
    }
  }
}
