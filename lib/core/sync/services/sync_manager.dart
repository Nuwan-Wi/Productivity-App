import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../database/database_helper.dart';
import '../models/sync_data.dart';
import 'google_drive_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SyncManager with ChangeNotifier {
  final GoogleDriveService _driveService;
  final Database _database;
  final _storage = const FlutterSecureStorage();
  
  bool _isSyncing = false;
  DateTime? _lastSyncTime;
  String? _syncError;
  String _deviceId = '';
  
  // Callback to reload all data after sync
  VoidCallback? onSyncCompleted;

  // Callback when Google Sign-In succeeds with account details
  void Function({String? displayName, String? email, String? photoUrl})?
      onGoogleSignedIn;

  SyncManager(this._driveService, this._database) {
    _initDeviceId();
  }

  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;
  String? get syncError => _syncError;
  bool get isSignedIn => _driveService.isSignedIn();
  String? get userDisplayName => _driveService.getCurrentUserName();
  String? get userPhotoUrl => _driveService.getCurrentUserPhotoUrl();
  String? get userEmail => _driveService.getCurrentUserEmail();
  String? get lastSignInError => _driveService.lastError;

  // Initialize device ID
  Future<void> _initDeviceId() async {
    String? storedId = await _storage.read(key: 'device_id');
    if (storedId == null) {
      storedId = const Uuid().v4();
      await _storage.write(key: 'device_id', value: storedId);
    }
    _deviceId = storedId;
  }

  // Sign in to Google Drive
  Future<bool> signIn() async {
    final success = await _driveService.signIn();
    if (success) {
      onGoogleSignedIn?.call(
        displayName: _driveService.getCurrentUserName(),
        email: _driveService.getCurrentUserEmail(),
        photoUrl: _driveService.getCurrentUserPhotoUrl(),
      );
      notifyListeners();
      // Perform initial sync after sign in
      await syncNow();
    }
    return success;
  }

  // Sign out
  Future<void> signOut() async {
    await _driveService.signOut();
    _lastSyncTime = null;
    _syncError = null;
    notifyListeners();
  }

  // Check internet connectivity
  Future<bool> _hasInternet() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Get local data
  Future<SyncData> _getLocalData() async {
  final tasks = await _database.query('tasks');
  final wishlist = await _database.query('wishlist');
  final grocery = await _database.query('grocery');
  
  // Check if expenses table exists
  List<Map<String, dynamic>> expenses = [];
  try {
    expenses = await _database.query('expenses');
  } catch (e) {
    print('Expenses table not found, using empty list');
  }

  return SyncData(
    lastUpdated: DateTime.now(),
    deviceId: _deviceId,
    tasks: tasks,
    wishlist: wishlist,
    grocery: grocery,
    expenses: expenses, // ← Safe, even if table doesn't exist
    settings: {},
  );
}

  Future<void> deleteCloudData() async {
      await _driveService.deleteAppData();
    }

  // Apply remote data to local database
  Future<void> _applyRemoteData(SyncData remoteData) async {
    // Clear existing data
    await _database.delete('tasks');
    await _database.delete('wishlist');
    await _database.delete('grocery');
    await _database.delete('expenses');

    // Insert remote data
    for (var task in remoteData.tasks) {
      await _database.insert('tasks', task);
    }
    for (var item in remoteData.wishlist) {
      await _database.insert('wishlist', item);
    }
    for (var item in remoteData.grocery) {
      await _database.insert('grocery', item);
    }
    for (var expense in remoteData.expenses) {
    await _database.insert('expenses', expense);
  }
  }

  // Perform sync
  Future<void> syncNow() async {
    if (_isSyncing || !_driveService.isSignedIn()) return;

    // Check internet
    if (!await _hasInternet()) {
      _syncError = 'No internet connection';
      notifyListeners();
      return;
    }

    _isSyncing = true;
    _syncError = null;
    notifyListeners();

    try {
      // Get local data
      final localData = await _getLocalData();
      print('Local data: ${localData.tasks.length} tasks, ${localData.wishlist.length} wishlist, ${localData.grocery.length} grocery');

      // Download remote data
      final remoteData = await _driveService.downloadData();

      if (remoteData == null) {
        // No remote data exists, upload local data
        print('No remote data found, uploading local data...');
        await _driveService.uploadData(localData);
      } else {
        print('Remote data found: ${remoteData.tasks.length} tasks, ${remoteData.wishlist.length} wishlist, ${remoteData.grocery.length} grocery');
        print('Local timestamp: ${localData.lastUpdated}');
        print('Remote timestamp: ${remoteData.lastUpdated}');
        
        // Compare timestamps (last-write-wins)
        if (remoteData.lastUpdated.isAfter(localData.lastUpdated)) {
          // Remote is newer, apply remote data
          print('Remote is newer, applying remote data to local database...');
          await _applyRemoteData(remoteData);
        } else {
          // Local is newer or same, upload local data
          print('Local is newer or same, uploading local data...');
          await _driveService.uploadData(localData);
        }
      }

      _lastSyncTime = DateTime.now();
      _syncError = null;
      print('Sync completed successfully at $_lastSyncTime');
      
      // Trigger callback to reload all providers
      if (onSyncCompleted != null) {
        onSyncCompleted!();
      }
    } catch (e) {
      _syncError = 'Sync failed: ${e.toString()}';
      print('Sync error: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // Auto sync (call this periodically or on app resume)
  Future<void> autoSync() async {
    if (!_driveService.isSignedIn()) return;
    
    // Don't auto-sync if last sync was less than 5 minutes ago
    if (_lastSyncTime != null) {
      final difference = DateTime.now().difference(_lastSyncTime!);
      if (difference.inMinutes < 5) return;
    }

    await syncNow();
  }

  String? getCurrentUserEmail() {
    return _driveService.getCurrentUserEmail();
  }
}