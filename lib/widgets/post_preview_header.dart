import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:tiktok_downloader/core/theme.dart';
import 'package:tiktok_downloader/models/tiktok_post.dart';

class PostPreviewHeader extends StatelessWidget {
  const PostPreviewHeader({super.key, required this.post});

  final TikTokPost post;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: CachedNetworkImage(
            imageUrl: post.cover,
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
                '@${post.author.uniqueId}',
                style: AppTheme.headline.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                post.author.nickname,
                style: AppTheme.subhead,
              ),
              if (post.title.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  post.title,
                  style: AppTheme.footnote,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              _MediaTypeBadge(post: post),
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaTypeBadge extends StatelessWidget {
  const _MediaTypeBadge({required this.post});

  final TikTokPost post;

  @override
  Widget build(BuildContext context) {
    final isVideo = post.isVideo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isVideo
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVideo ? CupertinoIcons.play_circle : CupertinoIcons.photo_on_rectangle,
            size: 14,
            color: isVideo ? AppColors.primary : AppColors.secondary,
          ),
          const SizedBox(width: 4),
          Text(
            isVideo ? 'Video' : '${post.images.length} Images',
            style: AppTheme.caption.copyWith(
              color: isVideo ? AppColors.primary : AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
