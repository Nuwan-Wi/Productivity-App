import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProfileProvider with ChangeNotifier {
  static const _keyName = 'profile_full_name';
  static const _keyEmail = 'profile_email';
  static const _keyPhone = 'profile_phone';
  static const _keyDob = 'profile_dob';
  static const _keyPhotoUrl = 'profile_photo_url';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _fullName = '';
  String _email = '';
  String _phone = '';
  String _photoUrl = '';
  DateTime? _dateOfBirth;
  bool _loaded = false;

  String get fullName => _fullName;
  String get email => _email;
  String get phone => _phone;
  String get photoUrl => _photoUrl;
  DateTime? get dateOfBirth => _dateOfBirth;
  bool get isLoaded => _loaded;
  bool get hasName => _fullName.trim().isNotEmpty;
  bool get hasPhoto => _photoUrl.trim().isNotEmpty;

  ProfileProvider() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final name = await _storage.read(key: _keyName);
      final email = await _storage.read(key: _keyEmail);
      final phone = await _storage.read(key: _keyPhone);
      final photoUrl = await _storage.read(key: _keyPhotoUrl);
      final dobStr = await _storage.read(key: _keyDob);

      _fullName = name ?? '';
      _email = email ?? '';
      _phone = phone ?? '';
      _photoUrl = photoUrl ?? '';
      if (dobStr != null && dobStr.isNotEmpty) {
        _dateOfBirth = DateTime.tryParse(dobStr);
      }
    } catch (_) {
      // Keep empty defaults if secure storage is unavailable
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  /// Saves profile details fetched from Google Sign-In.
  Future<void> saveFromGoogleAccount({
    String? displayName,
    String? email,
    String? photoUrl,
  }) async {
    bool changed = false;

    if (displayName != null && displayName.trim().isNotEmpty) {
      _fullName = displayName.trim();
      changed = true;
    }
    if (email != null && email.trim().isNotEmpty) {
      _email = email.trim();
      changed = true;
    }
    if (photoUrl != null && photoUrl.trim().isNotEmpty) {
      _photoUrl = photoUrl.trim();
      changed = true;
    }

    if (!changed) return;
    notifyListeners();

    try {
      await _storage.write(key: _keyName, value: _fullName);
      await _storage.write(key: _keyEmail, value: _email);
      await _storage.write(key: _keyPhotoUrl, value: _photoUrl);
    } catch (_) {}
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    DateTime? dateOfBirth,
  }) async {
    _fullName = fullName.trim();
    _email = email.trim();
    _phone = phone.trim();
    _dateOfBirth = dateOfBirth;
    notifyListeners();

    try {
      await _storage.write(key: _keyName, value: _fullName);
      await _storage.write(key: _keyEmail, value: _email);
      await _storage.write(key: _keyPhone, value: _phone);
      if (_dateOfBirth != null) {
        await _storage.write(
          key: _keyDob,
          value: _dateOfBirth!.toIso8601String(),
        );
      } else {
        await _storage.delete(key: _keyDob);
      }
    } catch (_) {}
  }

  Future<void> clearProfile() async {
    _fullName = '';
    _email = '';
    _phone = '';
    _photoUrl = '';
    _dateOfBirth = null;
    notifyListeners();

    try {
      await _storage.delete(key: _keyName);
      await _storage.delete(key: _keyEmail);
      await _storage.delete(key: _keyPhone);
      await _storage.delete(key: _keyPhotoUrl);
      await _storage.delete(key: _keyDob);
    } catch (_) {}
  }
}
