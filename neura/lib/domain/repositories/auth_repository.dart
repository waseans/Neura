/// An enum to represent the global authentication status of the app.
import '../entities/user_entity.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// The abstract contract for a repository that handles authentication.

abstract class AuthRepository {
  Stream<AuthStatus> get status;

  /// ✨ NEW: The contract for the signup method.
  Future<void> signup({
    required String username,
    required String email,
    required String phoneNumber,
    required String password,
  });

  Future<void> login({required String username, required String password});
  Future<UserEntity> getUserProfile();
  void logout();
  void dispose();
}
