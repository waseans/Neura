import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/token_model.dart';
import '../../domain/entities/user_entity.dart';

/// The concrete implementation of the [AuthRepository] contract.
class AuthRepositoryImpl implements AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final _controller = StreamController<AuthStatus>();

  // Define keys for secure storage for consistency.
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  AuthRepositoryImpl({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  }) : _dio = dio,
       _secureStorage = secureStorage {
    // Set baseUrl only once
    _dio.options.baseUrl = 'http://10.225.60.15:8000/';

    // 🔑 Interceptor to inject token into every request
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: _accessTokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    _checkToken();
  }

  /// Checks for a stored access token to determine initial auth state.
  Future<void> _checkToken() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    if (token != null) {
      _controller.add(AuthStatus.authenticated);
    } else {
      _controller.add(AuthStatus.unauthenticated);
    }
  }

  @override
  Stream<AuthStatus> get status async* {
    yield AuthStatus.unknown;
    yield* _controller.stream;
  }

  @override
  Future<void> signup({
    required String username,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        'auth/signup/',
        data: {
          'username': username,
          'email': email,
          'phone_number': phoneNumber,
          'password': password,
          'password2': password, // confirm password
        },
      );
      if (response.statusCode != 201) {
        throw Exception('Signup failed: ${response.data}');
      }
    } on DioException catch (e) {
      if (e.response?.data != null) {
        throw Exception('Signup failed: ${e.response!.data}');
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        'auth/login/',
        data: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final tokens = TokenModel.fromJson(response.data);
        await _secureStorage.write(key: _accessTokenKey, value: tokens.access);
        await _secureStorage.write(
          key: _refreshTokenKey,
          value: tokens.refresh,
        );
        _controller.add(AuthStatus.authenticated);
      } else {
        throw Exception('Login failed: Invalid response');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid username or password.');
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserEntity> getUserProfile() async {
    try {
      final response = await _dio.get('auth/profile/');
      if (response.statusCode == 200) {
        return UserEntity(
          id: response.data['id'],
          username: response.data['username'],
          email: response.data['email'],
        );
      } else {
        throw Exception('Failed to load user profile');
      }
    } catch (e) {
      print('Error fetching user profile: $e');
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    _controller.add(AuthStatus.unauthenticated);
  }

  @override
  void dispose() => _controller.close();
}
