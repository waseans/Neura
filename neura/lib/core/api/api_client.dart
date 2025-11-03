import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Creates and configures a single, centralized Dio instance for the entire app.
/// This class is a best practice for managing API clients, ensuring that all
/// repositories use the same configuration for base URLs and authentication.
class ApiClient {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  ApiClient(this._dio, this._secureStorage) {
    // An Interceptor is a powerful tool that allows us to execute code
    // before a request is sent or after a response is received.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // --- 1. Dynamically Set the Base URL ---
          // This logic automatically uses the correct IP address depending on the platform.
          const String emulatorIp = '10.0.2.2';
          const String physicalDeviceIp = '192.168.29.62'; // Your computer's IP

          // `kIsWeb` is false, and `Platform.isAndroid` is true only for the Android emulator.
          // For a physical device, we assume it's on the same Wi-Fi.
          final isEmulator = !kIsWeb && Platform.isAndroid;

          // We set the base URL here, including the '/api/' prefix from your urls.py.
          options.baseUrl =
              'http://${isEmulator ? emulatorIp : physicalDeviceIp}:8000/api';

          // --- 2. Add the Authentication Token ---
          // Read the saved access token from secure storage.
          final token = await _secureStorage.read(key: 'access_token');
          if (token != null) {
            // If the token exists, add it to the 'Authorization' header.
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Continue with the request.
          return handler.next(options);
        },
      ),
    );
  }

  /// A getter to expose the configured Dio instance to the repositories.
  Dio get dio => _dio;
}
