import '../../../../core/errors/app_failure.dart';
import '../../../../services/firebase_service.dart';
import '../../../../services/local_storage_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Hybrid Firebase + Offline-First AuthRepository implementation.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FirebaseService firebase,
    required LocalStorageService storage,
  })  : _firebase = firebase,
        _storage = storage;

  static const _sessionKey = 'assetra_current_user_v2';
  static const _usersKey = 'assetra_registered_users_v2';
  static const _credentialsKey = 'assetra_local_credentials_v2';

  final FirebaseService _firebase;
  final LocalStorageService _storage;

  @override
  Future<AppUser?> loadCurrentUser() async {
    final fbAuth = _firebase.auth;
    final firestore = _firebase.firestore;
    if (fbAuth != null && fbAuth.currentUser != null && firestore != null) {
      try {
        final fbUser = fbAuth.currentUser!;
        final doc = await firestore.collection('users').doc(fbUser.uid).get();
        if (doc.exists && doc.data() != null) {
          final user = AppUser.fromMap({...doc.data()!, 'id': fbUser.uid});
          await _storage.writeMap(_sessionKey, user.toMap());
          return user;
        }
      } catch (_) {
        // Fall through to cached session when offline.
      }
    }

    final cached = await _storage.readMap(_sessionKey);
    if (cached == null) return null;
    return AppUser.fromMap(cached);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const AppFailure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AppFailure('Password must be at least 6 characters.');
    }

    final fbAuth = _firebase.auth;
    final firestore = _firebase.firestore;
    if (fbAuth != null && firestore != null) {
      try {
        final cred = await fbAuth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        final uid = cred.user!.uid;
        final doc = await firestore.collection('users').doc(uid).get();
        final user = doc.exists && doc.data() != null
            ? AppUser.fromMap({...doc.data()!, 'id': uid})
            : AppUser(
                id: uid,
                name: cred.user?.displayName ?? cleanEmail.split('@').first,
                email: cleanEmail,
                role: UserRole.resident,
                createdAt: DateTime.now(),
              );
        await _upsertLocalUser(user);
        if (rememberMe) {
          await _storage.writeMap(_sessionKey, user.toMap());
        }
        return user;
      } catch (e) {
        throw AppFailure('Firebase sign-in failed: $e');
      }
    }

    // Offline-first local auth fallback.
    final creds = (await _storage.readMap(_credentialsKey)) ?? <String, dynamic>{};
    final users = await listUsers();
    final existingIndex =
        users.indexWhere((u) => u.email.toLowerCase() == cleanEmail);

    if (existingIndex != -1) {
      final storedPassword = creds[cleanEmail] as String?;
      if (storedPassword != null && storedPassword != password) {
        throw const AppFailure('Incorrect password for this account.');
      }
      final existingUser = users[existingIndex];
      if (rememberMe) {
        await _storage.writeMap(_sessionKey, existingUser.toMap());
      }
      return existingUser;
    }

    // First-time local login creates a local Resident account smoothly.
    final rawName = cleanEmail.split('@').first;
    final displayName =
        rawName.isEmpty ? 'Member' : rawName[0].toUpperCase() + rawName.substring(1);
    final newUser = AppUser(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      name: displayName,
      email: cleanEmail,
      role: UserRole.resident,
      createdAt: DateTime.now(),
    );
    creds[cleanEmail] = password;
    await _storage.writeMap(_credentialsKey, creds);
    await _upsertLocalUser(newUser);
    if (rememberMe) {
      await _storage.writeMap(_sessionKey, newUser.toMap());
    }
    return newUser;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String neighborhood = '',
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.length < 2) {
      throw const AppFailure('Please enter your full name.');
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const AppFailure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AppFailure('Password must be at least 6 characters.');
    }

    final fbAuth = _firebase.auth;
    final firestore = _firebase.firestore;
    if (fbAuth != null && firestore != null) {
      try {
        final cred = await fbAuth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        await cred.user?.updateDisplayName(cleanName);
        final user = AppUser(
          id: cred.user!.uid,
          name: cleanName,
          email: cleanEmail,
          role: role,
          neighborhood: neighborhood.trim(),
          createdAt: DateTime.now(),
        );
        await firestore.collection('users').doc(user.id).set(user.toMap());
        await _upsertLocalUser(user);
        await _storage.writeMap(_sessionKey, user.toMap());
        return user;
      } catch (e) {
        throw AppFailure('Firebase registration failed: $e');
      }
    }

    final users = await listUsers();
    if (users.any((u) => u.email.toLowerCase() == cleanEmail)) {
      throw const AppFailure('An account with this email already exists.');
    }

    final user = AppUser(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      role: role,
      neighborhood: neighborhood.trim(),
      createdAt: DateTime.now(),
    );

    final creds = (await _storage.readMap(_credentialsKey)) ?? <String, dynamic>{};
    creds[cleanEmail] = password;
    await _storage.writeMap(_credentialsKey, creds);
    await _upsertLocalUser(user);
    await _storage.writeMap(_sessionKey, user.toMap());
    return user;
  }

  @override
  Future<AppUser> signInAsGuest({UserRole role = UserRole.resident}) async {
    final guest = AppUser(
      id: 'guest_${role.name}',
      name: 'Guest ${role.label}',
      email: 'guest.${role.name}@assetra.local',
      role: role,
      neighborhood: 'Local Community',
      isGuest: true,
      createdAt: DateTime.now(),
    );
    await _storage.writeMap(_sessionKey, guest.toMap());
    return guest;
  }

  @override
  Future<String> sendPasswordReset({required String email}) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const AppFailure('Please enter a valid email address.');
    }

    final fbAuth = _firebase.auth;
    if (fbAuth != null) {
      try {
        await fbAuth.sendPasswordResetEmail(email: cleanEmail);
        return 'Password reset email sent to $cleanEmail via Firebase Auth.';
      } catch (e) {
        throw AppFailure('Failed to send Firebase reset email: $e');
      }
    }

    return 'Local recovery enabled: use verification code 246810 to reset your offline password for $cleanEmail.';
  }

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String resetCode,
    required String newPassword,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (newPassword.length < 6) {
      throw const AppFailure('New password must be at least 6 characters.');
    }

    final fbAuth = _firebase.auth;
    if (fbAuth != null) {
      try {
        await fbAuth.confirmPasswordReset(
          code: resetCode.trim(),
          newPassword: newPassword,
        );
        return;
      } catch (e) {
        throw AppFailure('Firebase password reset failed: $e');
      }
    }

    if (resetCode.trim() != '246810') {
      throw const AppFailure('Invalid local recovery code (use 246810 in offline mode).');
    }

    final creds = (await _storage.readMap(_credentialsKey)) ?? <String, dynamic>{};
    creds[cleanEmail] = newPassword;
    await _storage.writeMap(_credentialsKey, creds);
  }

  @override
  Future<AppUser> updateProfile(AppUser updated) async {
    final firestore = _firebase.firestore;
    if (firestore != null && !updated.isGuest) {
      try {
        await firestore.collection('users').doc(updated.id).set(updated.toMap());
      } catch (_) {}
    }

    await _upsertLocalUser(updated);
    await _storage.writeMap(_sessionKey, updated.toMap());
    return updated;
  }

  @override
  Future<List<AppUser>> listUsers() async {
    final firestore = _firebase.firestore;
    if (firestore != null) {
      try {
        final snapshot = await firestore.collection('users').get();
        if (snapshot.docs.isNotEmpty) {
          final remote = snapshot.docs
              .map((doc) => AppUser.fromMap({...doc.data(), 'id': doc.id}))
              .toList();
          await _storage.writeMapList(
            _usersKey,
            remote.map((u) => u.toMap()).toList(),
          );
          return remote;
        }
      } catch (_) {}
    }

    final raw = await _storage.readMapList(_usersKey);
    return raw.map(AppUser.fromMap).toList();
  }

  @override
  Future<AppUser> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    final users = await listUsers();
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) {
      throw const AppFailure('User record not found.');
    }
    final updated = users[idx].copyWith(role: role);
    await _upsertLocalUser(updated);

    final firestore = _firebase.firestore;
    if (firestore != null) {
      try {
        await firestore.collection('users').doc(userId).update({'role': role.name});
      } catch (_) {}
    }

    final current = await loadCurrentUser();
    if (current != null && current.id == userId) {
      await _storage.writeMap(_sessionKey, updated.toMap());
    }
    return updated;
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebase.auth?.signOut();
    } catch (_) {}
    await _storage.writeMap(_sessionKey, null);
  }

  Future<void> _upsertLocalUser(AppUser user) async {
    final users = await _storage.readMapList(_usersKey);
    final list = users.map(AppUser.fromMap).toList();
    final idx = list.indexWhere((u) => u.id == user.id || u.email == user.email);
    if (idx == -1) {
      list.add(user);
    } else {
      list[idx] = user;
    }
    await _storage.writeMapList(
      _usersKey,
      list.map((u) => u.toMap()).toList(),
    );
  }
}
