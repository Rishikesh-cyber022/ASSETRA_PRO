import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/core_providers.dart';
import '../../../../services/local_storage_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthState {
  const AuthState({
    this.initialized = false,
    this.onboardingCompleted = false,
    this.user,
    this.usersDirectory = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final bool initialized;
  final bool onboardingCompleted;
  final AppUser? user;
  final List<AppUser> usersDirectory;
  final bool isLoading;
  final String? errorMessage;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    bool? initialized,
    bool? onboardingCompleted,
    AppUser? user,
    bool clearUser = false,
    List<AppUser>? usersDirectory,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      initialized: initialized ?? this.initialized,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      user: clearUser ? null : (user ?? this.user),
      usersDirectory: usersDirectory ?? this.usersDirectory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController({
    required AuthRepository repository,
    required LocalStorageService storage,
  })  : _repository = repository,
        _storage = storage,
        super(const AuthState());

  static const _onboardingKey = 'assetra_onboarding_seen_v1';

  final AuthRepository _repository;
  final LocalStorageService _storage;

  Future<void> initialize() async {
    if (state.initialized) return;
    final seen = await _storage.readBool(_onboardingKey, defaultValue: false);
    final user = await _repository.loadCurrentUser();
    final users = await _repository.listUsers();
    state = state.copyWith(
      initialized: true,
      onboardingCompleted: seen,
      user: user,
      usersDirectory: users,
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await _storage.writeBool(_onboardingKey, true);
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.signIn(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      final users = await _repository.listUsers();
      state = state.copyWith(
        user: user,
        usersDirectory: users,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String neighborhood = '',
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
        neighborhood: neighborhood,
      );
      final users = await _repository.listUsers();
      state = state.copyWith(
        user: user,
        usersDirectory: users,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> signInAsGuest({UserRole role = UserRole.resident}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final user = await _repository.signInAsGuest(role: role);
    state = state.copyWith(user: user, isLoading: false);
  }

  Future<String?> sendPasswordReset(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final info = await _repository.sendPasswordReset(email: email);
      state = state.copyWith(isLoading: false);
      return info;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<bool> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _repository.confirmPasswordReset(
        email: email,
        resetCode: code,
        newPassword: newPassword,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> updateProfile(AppUser updated) async {
    final saved = await _repository.updateProfile(updated);
    final users = await _repository.listUsers();
    state = state.copyWith(user: saved, usersDirectory: users);
  }

  Future<void> updateUserRole(String userId, UserRole role) async {
    final updated = await _repository.updateUserRole(userId: userId, role: role);
    final users = await _repository.listUsers();
    state = state.copyWith(
      usersDirectory: users,
      user: state.user?.id == userId ? updated : state.user,
    );
  }

  Future<void> refreshUsers() async {
    final users = await _repository.listUsers();
    state = state.copyWith(usersDirectory: users);
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = state.copyWith(clearUser: true, clearError: true);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    firebase: ref.watch(firebaseServiceProvider),
    storage: ref.watch(localStorageServiceProvider),
  );
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    repository: ref.watch(authRepositoryProvider),
    storage: ref.watch(localStorageServiceProvider),
  );
});
