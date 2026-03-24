import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StorageHelperService {
  static const _channel = MethodChannel('com.yodow.yodow/storage');

  // --- Utility for getting SDK Version (Addresses Todo 8) ---
  
  static Future<int> getAndroidSdkVersion() async {
    if (!Platform.isAndroid) return -1;
    try {
      final int version = await _channel.invokeMethod('getAndroidSdkVersion');
      return version;
    } on PlatformException catch (e) {
      // This will fail until native implementation is done.
      // Fallback to a known pre-Android 10 value if we can't get it.
      // We use 28 (Android 9) as the boundary based on Manifest work.
      return 28; 
    }
  }

  // --- Unified Save Method (Addresses Todo 8, 9, 10, 11) ---

  /// Saves file bytes to the appropriate location based on Android version using MediaStore or legacy File API.
  /// Returns the final saved file path or null if save failed.
  static Future<String?> saveFileToDownloads({
    required String fileName,
    required Uint8List bytes,
    required String legacyDownloadPath, // Path resolved by DownloadProvider for pre-API 29
  }) async {
    if (!Platform.isAndroid) {
      return _saveLegacy(fileName, bytes, legacyDownloadPath);
    }

    final sdkVersion = await getAndroidSdkVersion();
    
    if (sdkVersion >= 29) {
      // Phase 4, Step 2: Android 10+ -> Use MediaStore API via Native Channel (Addresses Todo 9)
      try {
        // The native implementation handles setting RELATIVE_PATH = DIRECTORY_DOWNLOADS
        final savedPath = await _channel.invokeMethod<String>('saveFileToDownloadsNative', {
          'fileName': fileName,
          'bytes': bytes,
        });
        return savedPath;
      } on PlatformException catch (e) {
        // Addresses Todo 11 (Error handling)
        throw Exception('Native MediaStore save failed: ${e.message}');
      } on MissingPluginException {
        // Fallback to legacy method if native channel is not available
        return _saveLegacy(fileName, bytes, legacyDownloadPath);
      }
    } else {
      // Phase 4, Step 4: Android 9 and Below (API 28 and lower) -> Fallback to legacy File API (Addresses Todo 10)
      // This path is where old WRITE_EXTERNAL_STORAGE permission logic would apply (Phase 3).
      // Since we don't have permission handling implemented yet (Todo 6/7), we proceed with file system write,
      // which will rely on the user granting permission at runtime or the manifest restriction.
      return _saveLegacy(fileName, bytes, legacyDownloadPath);
    }
  }

  static Future<String?> _saveLegacy(String fileName, Uint8List bytes, String legacyPath) async {
    try {
      // Fallback logic using Dart File IO
      final dir = Directory(legacyPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final file = File(p.join(dir.path, fileName));
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      // Addresses Todo 11 (Error handling)
      throw Exception('Legacy file save failed: $e');
    }
  }
}