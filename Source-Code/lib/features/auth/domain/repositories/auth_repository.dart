import '../entities/app_user.dart';

/// Contract for authentication, recovery, and role-based user directory operations.
abstract class AuthRepository {
  Future<AppUser?> loadCurrentUser();

  Future<AppUser> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String neighborhood = '',
  });

  Future<AppUser> signInAsGuest({UserRole role = UserRole.resident});

  Future<String> sendPasswordReset({required String email});

  Future<void> confirmPasswordReset({
    required String email,
    required String resetCode,
    required String newPassword,
  });

  Future<AppUser> updateProfile(AppUser updated);

  Future<List<AppUser>> listUsers();

  Future<AppUser> updateUserRole({
    required String userId,
    required UserRole role,
  });

  Future<void> signOut();
}
