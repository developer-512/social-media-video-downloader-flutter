import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:tiktok_downloader/core/theme.dart';
import 'package:tiktok_downloader/models/tiktok_post.dart';
import 'package:tiktok_downloader/providers/media_provider.dart';

class VideoDownloadOptions extends StatelessWidget {
  const VideoDownloadOptions({
    super.key,
    required this.post,
    required this.isDownloading,
    required this.onDownload,
  });

  final TikTokPost post;
  final bool isDownloading;
  final Future<void> Function(VideoQuality quality) onDownload;

  @override
  Widget build(BuildContext context) {
    final options = <_VideoOption>[
      if (post.videoOptions.hdNoWatermark != null)
        _VideoOption(
          quality: VideoQuality.hdNoWatermark,
          title: 'HD Quality',
          subtitle: 'No watermark · Best quality',
          icon: CupertinoIcons.sparkles,
          accent: AppColors.primary,
        ),
      if (post.videoOptions.noWatermark != null)
        _VideoOption(
          quality: VideoQuality.noWatermark,
          title: 'Standard Quality',
          subtitle: 'No watermark',
          icon: CupertinoIcons.film,
          accent: AppColors.secondary,
        ),
      if (post.videoOptions.withWatermark != null)
        _VideoOption(
          quality: VideoQuality.withWatermark,
          title: 'With Watermark',
          subtitle: 'Original TikTok branding',
          icon: CupertinoIcons.tag,
          accent: AppColors.warning,
        ),
    ];

    if (options.isEmpty) {
      return Text(
        'No download options available for this video.',
        style: AppTheme.subhead,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Download Video', style: AppTheme.title3),
        const SizedBox(height: 4),
        Text('Choose your preferred quality', style: AppTheme.footnote),
        const SizedBox(height: 16),
        ...options.map(
          (option) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _VideoOptionTile(
              option: option,
              isDownloading: isDownloading,
              onTap: () => onDownload(option.quality),
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoOption {
  const _VideoOption({
    required this.quality,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final VideoQuality quality;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
}

class _VideoOptionTile extends StatelessWidget {
  const _VideoOptionTile({
    required this.option,
    required this.isDownloading,
    required this.onTap,
  });

  final _VideoOption option;
  final bool isDownloading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      child: InkWell(
        onTap: isDownloading ? null : onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppColors.separator.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: option.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(option.icon, color: option.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title, style: AppTheme.headline),
                    const SizedBox(height: 2),
                    Text(option.subtitle, style: AppTheme.footnote),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.arrow_down_circle,
                color: isDownloading ? AppColors.tertiaryLabel : option.accent,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
