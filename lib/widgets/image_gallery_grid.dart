import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:tiktok_downloader/core/theme.dart';

class ImageGalleryGrid extends StatelessWidget {
  const ImageGalleryGrid({
    super.key,
    required this.images,
    required this.selectedIndices,
    required this.onToggle,
    required this.onSelectAll,
    required this.onDeselectAll,
    required this.onDownload,
    required this.isDownloading,
  });

  final List<String> images;
  final Set<int> selectedIndices;
  final ValueChanged<int> onToggle;
  final VoidCallback onSelectAll;
  final VoidCallback onDeselectAll;
  final VoidCallback onDownload;
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    final allSelected = selectedIndices.length == images.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Download Images', style: AppTheme.title3),
                  const SizedBox(height: 4),
                  Text(
                    '${selectedIndices.length} of ${images.length} selected',
                    style: AppTheme.footnote,
                  ),
                ],
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onPressed: allSelected ? onDeselectAll : onSelectAll,
              child: Text(
                allSelected ? 'Deselect All' : 'Select All',
                style: AppTheme.callout.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.75,
          ),
          itemCount: images.length,
          itemBuilder: (context, index) {
            final isSelected = selectedIndices.contains(index);
            return _ImageTile(
              url: images[index],
              index: index,
              isSelected: isSelected,
              onTap: () => onToggle(index),
            );
          },
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: CupertinoButton.filled(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            padding: EdgeInsets.zero,
            onPressed: isDownloading || selectedIndices.isEmpty
                ? null
                : onDownload,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.arrow_down_to_line, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Download Selected (${selectedIndices.length})',
                  style: AppTheme.headline.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.url,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  final String url;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: isSelected ? [AppTheme.subtleShadow] : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium - 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: AppColors.groupedBackground),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.groupedBackground,
                  child: const Icon(CupertinoIcons.photo),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: AppTheme.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
