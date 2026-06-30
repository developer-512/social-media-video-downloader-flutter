import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:tiktok_downloader/core/theme.dart';
import 'package:tiktok_downloader/models/youtube_video.dart';

class YouTubeDownloadOptions extends StatelessWidget {
  const YouTubeDownloadOptions({
    super.key,
    required this.video,
    required this.isDownloading,
    required this.onDownload,
  });

  final YouTubeVideo video;
  final bool isDownloading;
  final Future<void> Function(YouTubeFormat format) onDownload;

  @override
  Widget build(BuildContext context) {
    if (!video.hasFormats) {
      return Text(
        'No download options available for this video.',
        style: AppTheme.subhead,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Download', style: AppTheme.title3),
        const SizedBox(height: 4),
        Text(
          video.isShort
              ? 'Choose audio or video quality for this Short'
              : 'Choose audio or video quality',
          style: AppTheme.footnote,
        ),
        const SizedBox(height: 16),
        ...video.formats.map(
          (format) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FormatTile(
              format: format,
              isDownloading: isDownloading,
              onTap: () => onDownload(format),
            ),
          ),
        ),
      ],
    );
  }
}

class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.format,
    required this.isDownloading,
    required this.onTap,
  });

  final YouTubeFormat format;
  final bool isDownloading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = switch (format.type) {
      YouTubeFormatType.audio => AppColors.secondary,
      YouTubeFormatType.muxed => AppColors.primary,
      YouTubeFormatType.separate => AppColors.warning,
    };
    final icon = switch (format.type) {
      YouTubeFormatType.audio => CupertinoIcons.music_note_2,
      YouTubeFormatType.muxed => CupertinoIcons.film,
      YouTubeFormatType.separate => CupertinoIcons.sparkles,
    };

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
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(format.label, style: AppTheme.headline),
                    const SizedBox(height: 2),
                    Text(format.subtitle, style: AppTheme.footnote),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.arrow_down_circle,
                color: isDownloading ? AppColors.tertiaryLabel : accent,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
