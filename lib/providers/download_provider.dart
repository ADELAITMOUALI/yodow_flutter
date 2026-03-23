// lib/providers/download_provider.dart

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/download_item.dart';
import '../services/downloader_service.dart';

class DownloadProvider extends ChangeNotifier {
  final _service = DownloaderService();

  // ── State ──────────────────────────────────────────────────────────────────
  final List<DownloadItem>  queue        = [];
  VideoInfo?                currentInfo;
  bool                      isFetching   = false;
  bool                      isDownloading = false;
  String?                   fetchError;
  String                    downloadPath = '';

  // ── Init ───────────────────────────────────────────────────────────────────
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    downloadPath = prefs.getString('download_path') ?? await _defaultPath();
    notifyListeners();
  }

  Future<String> _defaultPath() async {
    if (Platform.isAndroid) {
      // Prefer external storage
      final dirs = await getExternalStorageDirectories();
      if (dirs != null && dirs.isNotEmpty) {
        return '${dirs.first.path}/YoDow';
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

  // ── Metadata fetch ─────────────────────────────────────────────────────────
  Future<void> fetchInfo(String url) async {
    if (!DownloaderService.isYoutubeUrl(url)) {
      fetchError = 'Not a valid YouTube URL.';
      notifyListeners();
      return;
    }

    isFetching  = true;
    fetchError  = null;
    currentInfo = null;
    notifyListeners();

    try {
      currentInfo = await _service.fetchInfo(url);
    } catch (e) {
      fetchError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isFetching = false;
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
  Future<void> startDownload() async {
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
    DownloadStatus status, {
    String? path,
  }) {
    final idx = queue.indexWhere((i) => i.id == videoId);
    if (idx < 0) return;
    queue[idx] = queue[idx].copyWith(
      status: status,
      progress: status == DownloadStatus.complete ? 100 : queue[idx].progress,
      savedPath: path,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
