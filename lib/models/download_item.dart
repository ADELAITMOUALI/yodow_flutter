// lib/models/download_item.dart

enum DownloadStatus { queued, preparing, downloading, complete, error }

class DownloadItem {
  final String id;
  final String title;
  double progress;        // 0.0 – 100.0
  DownloadStatus status;
  String? savedPath;

  DownloadItem({
    required this.id,
    required this.title,
    this.progress = 0,
    this.status = DownloadStatus.queued,
    this.savedPath,
  });

  DownloadItem copyWith({
    double? progress,
    DownloadStatus? status,
    String? savedPath,
  }) =>
      DownloadItem(
        id: id,
        title: title,
        progress: progress ?? this.progress,
        status: status ?? this.status,
        savedPath: savedPath ?? this.savedPath,
      );
}

class VideoInfo {
  final String id;
  final String title;
  final String author;
  final Duration duration;
  final bool isPlaylist;
  final int videoCount;    // > 1 only for playlists
  final String? thumbnailUrl;
  final String url;

  const VideoInfo({
    required this.id,
    required this.title,
    required this.author,
    required this.duration,
    required this.isPlaylist,
    required this.videoCount,
    required this.url,
    this.thumbnailUrl,
  });

  String get durationLabel {
    if (isPlaylist) return '$videoCount videos';
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
