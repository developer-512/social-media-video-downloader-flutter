import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:tiktok_downloader/core/theme.dart';
import 'package:tiktok_downloader/models/media_content.dart';

class PostPreviewHeader extends StatelessWidget {
  const PostPreviewHeader({super.key, required this.content});

  final MediaContent content;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: CachedNetworkImage(
            imageUrl: content.cover,
            width: 88,
            height: 88,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              color: AppColors.groupedBackground,
              child: const Center(
                child: CupertinoActivityIndicator(),
              ),
            ),
            errorWidget: (_, _, _) => Container(
              color: AppColors.groupedBackground,
              child: const Icon(CupertinoIcons.photo, color: AppColors.tertiaryLabel),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                content.authorLabel,
                style: AppTheme.headline.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                content.authorName,
                style: AppTheme.subhead,
              ),
              if (content.title.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  content.title,
                  style: AppTheme.footnote,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              _MediaTypeBadge(content: content),
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaTypeBadge extends StatelessWidget {
  const _MediaTypeBadge({required this.content});

  final MediaContent content;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (content) {
      TikTokMediaContent(:final post) when post.isVideo => (
          'TikTok Video',
          CupertinoIcons.play_circle,
          AppColors.primary,
        ),
      TikTokMediaContent(:final post) => (
          '${post.images.length} Images',
          CupertinoIcons.photo_on_rectangle,
          AppColors.secondary,
        ),
      YouTubeMediaContent(:final video) when video.isShort => (
          'YouTube Short',
          CupertinoIcons.play_rectangle,
          AppColors.warning,
        ),
      YouTubeMediaContent() => (
          'YouTube Video',
          CupertinoIcons.play_rectangle,
          AppColors.warning,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
