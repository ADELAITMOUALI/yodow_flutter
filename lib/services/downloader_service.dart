// lib/services/downloader_service.dart
//
// Dart-native equivalent of yt-dlp via youtube_explode_dart.
// Fetches video/playlist metadata and downloads the best available stream.

import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:yodow/services/storage_helper_service.dart';

import '../models/download_item.dart';

typedef ProgressCallback = void Function(String videoId, String title, double pct);
typedef StatusCallback  = void Function(String videoId, String title, DownloadStatus status, {String? path});

class DownloaderService {
  final _yt  = YoutubeExplode();
  final _dio = Dio(BaseOptions(receiveTimeout: const Duration(minutes: 30)));

  // ── Validation ────────────────────────────────────────────────────────────

  static bool isYoutubeUrl(String url) {
    final u = url.trim().toLowerCase();
    return u.contains('youtube.com/') || u.contains('youtu.be/');
  }

  static bool isPlaylistUrl(String url) =>
      url.contains('playlist?list=') || url.contains('&list=');

  static String? extractVideoId(String url) {
    if (isPlaylistUrl(url)) return null;
    final exp = RegExp(r'(?:v=|/)([0-9A-Za-z_-]{11})(?:\?|&|/|$)');
    final match = exp.firstMatch(url);
    if (match != null) {
      return match.group(1);
    }
    return null;
  }

  // ── Metadata fetch ────────────────────────────────────────────────────────

  Future<VideoInfo> fetchInfo(String url) async {
    if (isPlaylistUrl(url)) {
      final playlistId = PlaylistId(url);
      final playlist   = await _yt.playlists.get(playlistId);
      final videos     = await _yt.playlists.getVideos(playlistId).toList();
      return VideoInfo(
        id:          playlist.id.value,
        title:       playlist.title,
        author:      playlist.author,
        duration:    Duration.zero,
        isPlaylist:  true,
        videoCount:  videos.length,
        url:         url,
        thumbnailUrl: videos.isNotEmpty
            ? videos.first.thumbnails.highResUrl
            : null,
      );
    }

    final extractedId = extractVideoId(url);
    if (extractedId == null) {
      throw Exception('Could not extract video ID from URL');
    }
    
    final videoId = VideoId(extractedId);
    final video   = await _yt.videos.get(videoId);
    return VideoInfo(
      id:          video.id.value,
      title:       video.title,
      author:      video.author,
      duration:    video.duration ?? Duration.zero,
      isPlaylist:  false,
      videoCount:  1,
      url:         url,
      thumbnailUrl: video.thumbnails.highResUrl,
    );
  }

  // ── Download ──────────────────────────────────────────────────────────────

  Future<void> downloadUrl({
    required String url,
    required String downloadPath,
    required ProgressCallback onProgress,
    required StatusCallback   onStatus,
    bool audioOnly = false,
  }) async {
    if (isPlaylistUrl(url)) {
      await _downloadPlaylist(
        url: url,
        downloadPath: downloadPath,
        onProgress: onProgress,
        onStatus: onStatus,
        audioOnly: audioOnly,
      );
    } else {
      final extractedId = extractVideoId(url);
      if (extractedId == null) {
        onStatus(url, 'Unknown', DownloadStatus.error);
        return;
      }
      await _downloadSingle(
        videoId: VideoId(extractedId),
        downloadPath: downloadPath,
        onProgress: onProgress,
        onStatus: onStatus,
        audioOnly: audioOnly,
      );
    }
  }

  Future<void> _downloadPlaylist({
    required String url,
    required String downloadPath,
    required ProgressCallback onProgress,
    required StatusCallback   onStatus,
    bool audioOnly = false,
  }) async {
    final playlistId = PlaylistId(url);
    final playlist   = await _yt.playlists.get(playlistId);

    // Playlist folder instead of author
    final folder = p.join(downloadPath, _sanitize(playlist.title));
    await Directory(folder).create(recursive: true);

    final videos = <Video>[];
    await for (final video in _yt.playlists.getVideos(playlistId)) {
      videos.add(video);
      onStatus(video.id.value, video.title, DownloadStatus.preparing);
    }

    for (final video in videos) {
      await _downloadSingle(
        videoId: video.id,
        downloadPath: folder,
        onProgress: onProgress,
        onStatus: onStatus,
        titleOverride: video.title,
        audioOnly: audioOnly,
      );
    }
  }

  Future<void> _downloadSingle({
    required VideoId videoId,
    required String  downloadPath,
    required ProgressCallback onProgress,
    required StatusCallback   onStatus,
    String? titleOverride,
    bool audioOnly = false,
  }) async {
    late Video video;
    try {
      video = await _yt.videos.get(videoId);
    } catch (e) {
      onStatus(videoId.value, 'Unknown', DownloadStatus.error);
      return;
    }

    final title = titleOverride ?? video.title;
    final id    = videoId.value;

    onStatus(id, title, DownloadStatus.preparing);

    try {
      // ── Get stream manifest ──────────────────────────────────────────────
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);

      // Prefer muxed (video+audio in one stream) for simplicity.
      // Falls back to highest-quality muxed if separate streams require ffmpeg.
      StreamInfo streamInfo;
      if (audioOnly) {
        streamInfo = manifest.audioOnly.withHighestBitrate();
      } else if (manifest.muxed.isNotEmpty) {
        streamInfo = manifest.muxed.reduce((a, b) => 
            a.videoResolution.height > b.videoResolution.height ? a : b);
      } else {
        streamInfo = manifest.audioOnly.withHighestBitrate();
      }

      // ── Build output path ────────────────────────────────────────────────
      final channelFolder = p.join(downloadPath, _sanitize(video.author));
      await Directory(channelFolder).create(recursive: true);

      final ext      = streamInfo.container.name;          // mp4 / webm / m4a
      final fileName = '${_sanitize(title)}.$ext';
      final filePath = p.join(channelFolder, fileName);

      // ── Stream download via Dio with progress ────────────────────────────
      final streamUrl = streamInfo.url.toString();

      final response = await _dio.get<Uint8List>(
        streamUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'User-Agent': 'Mozilla/5.0 (compatible; YoDow/1.0)',
          },
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress(id, title, received / total * 100);
          }
        },
      );
      final bytes = Uint8List.fromList(response.data!);
      final savedPath = await StorageHelperService.saveFileToDownloads(
        fileName: fileName,
        bytes: bytes,
        legacyDownloadPath: channelFolder,
      );

      onStatus(id, title, DownloadStatus.complete, path: savedPath);
    } catch (e) {
      onStatus(id, title, DownloadStatus.error);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Remove filesystem-unsafe characters from a name.
  static String _sanitize(String name) =>
      name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').trim();

  void dispose() {
    _yt.close();
    _dio.close();
  }
}