// lib/providers/download_provider.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/download_item.dart';
import '../services/downloader_service.dart';
import '../services/storage_helper_service.dart';

class DownloadProvider extends ChangeNotifier {
  final _service = DownloaderService();

  // ── State ──────────────────────────────────────────────────────────────────
  final List<DownloadItem>  queue        = [];
  VideoInfo?                currentInfo;
  bool                      isLoading   = false;
  bool                      isDownloading = false;
  String?                   fetchError;
  String                    downloadPath = '';
  
  // ── Notifications ──────────────────────────────────────────────────────────
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  // ── Init ───────────────────────────────────────────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedPath = prefs.getString('download_path');

    if (Platform.isAndroid && savedPath != null) {
      // Check if the saved path is in the old scoped storage directory (contains /Android/data/)
      if (savedPath.contains('/Android/data/')) {
        // Migrate to new path (which will be the public Downloads directory via _defaultPath)
        downloadPath = await _defaultPath();
        await saveDownloadPath(downloadPath); // Overwrite SharedPreferences
        notifyListeners();
        return;
      }
    }

    downloadPath = savedPath ?? await _defaultPath();
    notifyListeners();
  }

  Future<String> _defaultPath() async {
    if (Platform.isAndroid) {
      // Target public Downloads directory
      final dir = await getDownloadsDirectory();
      if (dir != null) {
        return '${dir.path}/YoDow';
      }
    }
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/YoDow';
  }

  // ── Settings ───────────────────────────────────────────────────────────────
  Future<void> saveDownloadPath(String path) async {
    downloadPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('download_path', path);
    notifyListeners();
  }

  Future<void> pickDownloadPath() async {
    String? selectedDirectory = await FilePicker.platform.getDirectoryPath();

    if (selectedDirectory != null) {
      await saveDownloadPath(selectedDirectory);
    }
  }

  // ── Metadata fetch ─────────────────────────────────────────────────────────
  Future<void> fetchInfo(String url) async {
    if (!DownloaderService.isYoutubeUrl(url)) {
      fetchError = 'Not a valid YouTube URL.';
      notifyListeners();
      return;
    }

    isLoading  = true;
    fetchError  = null;
    currentInfo = null;
    notifyListeners();

    try {
      final id = DownloaderService.extractVideoId(url);
      if (id == null && !DownloaderService.isPlaylistUrl(url)) {
        throw Exception("Could not extract video ID from URL");
      }
      currentInfo = await _service.fetchInfo(url);
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('VideoUnplayableException') || errorStr.contains('private') || errorStr.contains('locked')) {
        fetchError = 'This video is private or region-locked and cannot be downloaded.';
      } else {
        fetchError = 'Unsupported URL or video unavailable. Check the link and try again.';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearInfo() {
    currentInfo = null;
    fetchError  = null;
    notifyListeners();
  }

  void clearError() {
    fetchError = null;
    notifyListeners();
  }

  // ── Download ───────────────────────────────────────────────────────────────
  Future<void> startDownload({bool audioOnly = false}) async {
    final info = currentInfo;
    if (info == null || isDownloading) return;

    isDownloading = true;
    notifyListeners();

    // Ensure download directory exists
    await Directory(downloadPath).create(recursive: true);

    await _service.downloadUrl(
      url: info.url,
      downloadPath: downloadPath,
      onProgress: _handleProgress,
      onStatus:   _handleStatus,
      audioOnly: audioOnly,
    );

    isDownloading = false;
    notifyListeners();
  }

  void _handleProgress(String videoId, String title, double pct) {
    final idx = queue.indexWhere((i) => i.id == videoId);
    if (idx < 0) {
      queue.add(DownloadItem(
        id: videoId,
        title: title,
        progress: pct,
        status: DownloadStatus.downloading,
      ));
    } else {
      queue[idx] = queue[idx].copyWith(
        progress: pct,
        status: DownloadStatus.downloading,
      );
    }
    notifyListeners();
  }

  void _handleStatus(
    String videoId,
    String title,
    DownloadStatus status, {
    String? path,
  }) {
    final idx = queue.indexWhere((i) => i.id == videoId);
    if (idx < 0) {
      queue.add(DownloadItem(
        id: videoId,
        title: title,
        status: status,
      ));
    } else {
      queue[idx] = queue[idx].copyWith(
        status: status,
        progress: status == DownloadStatus.complete ? 100 : queue[idx].progress,
        savedPath: path,
      );
    }
    
    // Show notification for completed downloads
    if (status == DownloadStatus.complete) {
      _showDownloadCompleteNotification(title);
    }
    
    notifyListeners();
  }

  Future<void> _showDownloadCompleteNotification(String title) async {
    try {
      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch,
        'Download Complete',
        'File "$title" has been saved to your Downloads folder.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'download_channel',
            'Download Notifications',
            channelDescription: 'Notifications for download completions',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: false,
          ),
        ),
      );
    } catch (e) {
      // Ignore notification errors
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
