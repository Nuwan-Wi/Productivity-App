import 'dart:convert';
import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import '../models/sync_data.dart';

class GoogleDriveService {
  static const String _appDataFileName = 'productivity_app_data.json';
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
      'https://www.googleapis.com/auth/drive.appdata',
    ],
  );

  drive.DriveApi? _driveApi;
  GoogleSignInAccount? _currentUser;
  String? _lastError;

  String? get lastError => _lastError;

  // Sign in with Google
  Future<bool> signIn() async {
    _lastError = null;
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        _lastError = 'Sign-in cancelled';
        return false;
      }

      _currentUser = account;
      final authHeaders = await account.authHeaders;
      final authenticateClient = GoogleAuthClient(authHeaders);
      _driveApi = drive.DriveApi(authenticateClient);

      return true;
    } catch (e) {
      _lastError = e.toString();
      print('Error signing in: $e');
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _driveApi = null;
  }

  // Check if signed in
  bool isSignedIn() {
    return _currentUser != null;
  }

  // Get current user email
  String? getCurrentUserEmail() {
    return _currentUser?.email;
  }

  // Get current user display name
  String? getCurrentUserName() {
    return _currentUser?.displayName;
  }

  // Get current user photo URL
  String? getCurrentUserPhotoUrl() {
    return _currentUser?.photoUrl;
  }

  // Upload data to Drive App Data folder
  Future<bool> uploadData(SyncData data) async {
    if (_driveApi == null) return false;

    try {
      final jsonData = jsonEncode(data.toJson());
      final fileId = await _findAppDataFile();

      if (fileId != null) {
        // Update existing file
        await _driveApi!.files.update(
          drive.File(),
          fileId,
          uploadMedia: drive.Media(
            Stream.value(utf8.encode(jsonData)),
            jsonData.length,
          ),
        );
      } else {
        // Create new file
        final file = drive.File()
          ..name = _appDataFileName
          ..parents = ['appDataFolder'];

        await _driveApi!.files.create(
          file,
          uploadMedia: drive.Media(
            Stream.value(utf8.encode(jsonData)),
            jsonData.length,
          ),
        );
      }

      return true;
    } catch (e) {
      print('Error uploading data: $e');
      return false;
    }
  }

  // Download data from Drive App Data folder
  Future<SyncData?> downloadData() async {
    if (_driveApi == null) return null;

    try {
      final fileId = await _findAppDataFile();
      if (fileId == null) return null;

      final response = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final dataBytes = await _mediaToBytes(response);
      final jsonString = utf8.decode(dataBytes);
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      return SyncData.fromJson(jsonData);
    } catch (e) {
      print('Error downloading data: $e');
      return null;
    }
  }

  // Find the app data file
  Future<String?> _findAppDataFile() async {
    if (_driveApi == null) return null;

    try {
      final fileList = await _driveApi!.files.list(
        spaces: 'appDataFolder',
        q: "name='$_appDataFileName'",
      );

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        return fileList.files!.first.id;
      }
      return null;
    } catch (e) {
      print('Error finding app data file: $e');
      return null;
    }
  }

  // Helper to convert Media to bytes
  Future<List<int>> _mediaToBytes(drive.Media media) async {
    final completer = <int>[];
    await for (var data in media.stream) {
      completer.addAll(data);
    }
    return completer;
  }

  // Delete app data (for testing or account removal)
  Future<bool> deleteAppData() async {
    if (_driveApi == null) return false;

    try {
      final fileId = await _findAppDataFile();
      if (fileId != null) {
        await _driveApi!.files.delete(fileId);
      }
      return true;
    } catch (e) {
      print('Error deleting app data: $e');
      return false;
    }
  }
}

// Custom HTTP client for Google API authentication
class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}