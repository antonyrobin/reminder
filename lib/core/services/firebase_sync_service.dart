import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../models/user_model.dart';
import '../constants/app_enums.dart';
import 'local_storage_service.dart';

class FirebaseSyncService {
  final LocalStorageService _storage;
  bool _isOnline = true;
  bool _isSyncing = false;

  final _syncStatusController = StreamController<SyncStatusState>.broadcast();
  final _connectivityController = StreamController<bool>.broadcast();

  FirebaseSyncService(this._storage);

  Stream<SyncStatusState> get syncStatusStream => _syncStatusController.stream;
  Stream<bool> get connectivityStream => _connectivityController.stream;
  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  void toggleOnlineStatus(bool online) {
    _isOnline = online;
    _connectivityController.add(_isOnline);
    if (_isOnline) {
      triggerBackgroundSync();
    } else {
      _syncStatusController.add(SyncStatusState.pendingSync);
    }
  }

  // --- Auth operations ---
  Future<UserModel> signInWithGoogle() async {
    // Simulates Firebase Auth Google Provider
    await Future.delayed(const Duration(milliseconds: 800));
    final user = UserModel(
      uid: 'firebase_google_102938',
      email: 'user.techmind@gmail.com',
      displayName: 'Alex Rivers',
      photoUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb',
      isAnonymous: false,
      createdAt: DateTime.now(),
    );
    await _storage.saveUser(user);
    triggerBackgroundSync();
    return user;
  }

  Future<UserModel> signInWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final name = email.split('@').first;
    final user = UserModel(
      uid: 'firebase_email_${email.hashCode}',
      email: email,
      displayName: name.toUpperCase(),
      isAnonymous: false,
      createdAt: DateTime.now(),
    );
    await _storage.saveUser(user);
    triggerBackgroundSync();
    return user;
  }

  Future<UserModel> signInWithApple() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final user = UserModel(
      uid: 'firebase_apple_987654',
      email: 'apple.user@icloud.com',
      displayName: 'Apple User',
      isAnonymous: false,
      createdAt: DateTime.now(),
    );
    await _storage.saveUser(user);
    triggerBackgroundSync();
    return user;
  }

  Future<UserModel> signInAsGuest() async {
    final guest = UserModel.guest();
    await _storage.saveUser(guest);
    return guest;
  }

  Future<void> signOut() async {
    await _storage.clearUser();
  }

  // --- Sync Engine ---
  Future<void> triggerBackgroundSync() async {
    if (!_isOnline || _isSyncing) return;
    _isSyncing = true;
    _syncStatusController.add(SyncStatusState.syncing);

    try {
      final queue = _storage.getSyncQueue();
      if (queue.isEmpty) {
        _isSyncing = false;
        _syncStatusController.add(SyncStatusState.synced);
        return;
      }

      debugPrint('Syncing ${queue.length} pending items to Firestore...');
      await Future.delayed(const Duration(milliseconds: 1200));

      final items = _storage.getReminders();
      final updatedItems = items.map((item) {
        if (item.syncStatus == SyncStatusState.pendingSync ||
            item.syncStatus == SyncStatusState.error) {
          return item.copyWith(syncStatus: SyncStatusState.synced);
        }
        return item;
      }).toList();

      await _storage.saveReminders(updatedItems);
      await _storage.clearSyncQueue();

      _isSyncing = false;
      _syncStatusController.add(SyncStatusState.synced);
    } catch (e) {
      _isSyncing = false;
      _syncStatusController.add(SyncStatusState.error);
    }
  }

  // Multi-user Sharing helper
  bool canShareReminders(UserModel? user) {
    if (user == null) return false;
    return !user.isAnonymous;
  }
}
