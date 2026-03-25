// lib/widgets/queue_item_tile.dart

import 'package:flutter/material.dart';
import '../models/download_item.dart';
import '../theme/app_colors.dart';

class QueueItemTile extends StatelessWidget {
  final DownloadItem item;

  const QueueItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final (icon, color, backgroundColor) = switch (item.status) {
      DownloadStatus.complete    => (Icons.check_circle_outline, AppColors.success, AppColors.success.withOpacity(0.1)),
      DownloadStatus.error       => (Icons.error_outline, AppColors.primary, AppColors.primary.withOpacity(0.1)),
      DownloadStatus.downloading => (Icons.downloading, AppColors.primary, AppColors.primary.withOpacity(0.1)),
      DownloadStatus.preparing   => (Icons.hourglass_bottom, AppColors.primary, AppColors.primary.withOpacity(0.1)),
      DownloadStatus.queued      => (Icons.hourglass_empty, Colors.grey, Colors.grey.withOpacity(0.1)),
    };

    final progressText = switch (item.status) {
      DownloadStatus.complete  => 'Done',
      DownloadStatus.error     => 'Error',
      DownloadStatus.preparing => 'Preparing...',
      DownloadStatus.queued    => 'Queued',
      _                        => '${item.progress.toInt()}%',
    };

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: item.status == DownloadStatus.preparing || item.status == DownloadStatus.queued
                  ? LinearProgressIndicator(
                      minHeight: 5,
                      backgroundColor: Colors.grey[200],
                      color: item.status == DownloadStatus.preparing ? AppColors.primary : Colors.grey,
                    )
                  : LinearProgressIndicator(
                      value: item.progress / 100,
                      minHeight: 5,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        item.status == DownloadStatus.complete
                            ? AppColors.success
                            : item.status == DownloadStatus.error
                                ? Colors.grey
                                : AppColors.primary,
                      ),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          progressText,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
