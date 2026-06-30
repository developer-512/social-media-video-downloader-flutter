import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:tiktok_downloader/core/theme.dart';
import 'package:tiktok_downloader/models/media_content.dart';
import 'package:tiktok_downloader/models/youtube_video.dart';
import 'package:tiktok_downloader/providers/media_provider.dart';
import 'package:tiktok_downloader/widgets/glass_card.dart';
import 'package:tiktok_downloader/widgets/image_gallery_grid.dart';
import 'package:tiktok_downloader/widgets/post_preview_header.dart';
import 'package:tiktok_downloader/widgets/url_input_section.dart';
import 'package:tiktok_downloader/widgets/video_download_options.dart';
import 'package:tiktok_downloader/widgets/youtube_download_options.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    FocusScope.of(context).unfocus();
    final provider = context.read<MediaProvider>();
    await provider.fetchPost(_urlController.text);
    if (!mounted) return;
    if (provider.errorMessage != null) {
      _showSnack(provider.errorMessage!, isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(isError ? 'Error' : 'Success'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadVideo(MediaProvider provider, VideoQuality quality) async {
    final ok = await provider.downloadVideo(quality);
    if (!mounted) return;
    if (ok) {
      _showSnack(provider.lastDownloadMessage ?? 'Saved to your gallery');
    } else {
      _showSnack(provider.errorMessage ?? 'Download failed', isError: true);
    }
  }

  Future<void> _downloadYouTube(
    MediaProvider provider,
    YouTubeFormat format,
  ) async {
    final ok = await provider.downloadYouTubeFormat(format);
    if (!mounted) return;
    if (ok) {
      _showSnack(provider.lastDownloadMessage ?? 'Saved to your gallery');
    } else {
      _showSnack(provider.errorMessage ?? 'Download failed', isError: true);
    }
  }

  Future<void> _downloadImages(MediaProvider provider) async {
    final ok = await provider.downloadSelectedImages();
    if (!mounted) return;
    if (ok) {
      _showSnack('Saved to your gallery');
    } else {
      _showSnack(provider.errorMessage ?? 'Download failed', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MediaProvider>(
      builder: (context, provider, _) {
        return CupertinoPageScaffold(
          backgroundColor: AppColors.background,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(
                  'Video\nDownloader',
                  style: AppTheme.display,
                ),
                backgroundColor: AppColors.background.withValues(alpha: 0.92),
                border: null,
                trailing: provider.hasContent
                    ? CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: provider.isLoading || provider.isDownloading
                            ? null
                            : () {
                                provider.clearPost();
                                _urlController.clear();
                              },
                        child: const Icon(CupertinoIcons.xmark_circle_fill),
                      )
                    : null,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GlassCard(
                        child: UrlInputSection(
                          controller: _urlController,
                          onSubmit: _analyze,
                          isLoading: provider.isLoading,
                        ),
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
                      if (provider.isLoading) ...[
                        const SizedBox(height: 32),
                        const Center(child: CupertinoActivityIndicator(radius: 16)),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            'Fetching media…',
                            style: AppTheme.subhead,
                          ),
                        ),
                      ],
                      if (provider.hasContent && !provider.isLoading) ...[
                        const SizedBox(height: 24),
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PostPreviewHeader(content: provider.content!),
                              const SizedBox(height: 24),
                              const Divider(height: 1, color: AppColors.separator),
                              const SizedBox(height: 24),
                              ..._buildDownloadSection(provider),
                            ],
                          ),
                        ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.04, end: 0),
                      ],
                      if (provider.isDownloading) ...[
                        const SizedBox(height: 24),
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSmall),
                                child: SizedBox(
                                  height: 6,
                                  child: LinearProgressIndicator(
                                    value: provider.downloadProgress,
                                    backgroundColor: AppColors.groupedBackground,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                provider.downloadLabel,
                                style: AppTheme.subhead,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        'Paste a TikTok or YouTube link to download videos in multiple qualities, audio as MP3, or save TikTok photo slideshows.',
                        style: AppTheme.footnote,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildDownloadSection(MediaProvider provider) {
    final content = provider.content!;

    return switch (content) {
      YouTubeMediaContent(:final video) => [
          YouTubeDownloadOptions(
            video: video,
            isDownloading: provider.isDownloading,
            onDownload: (format) => _downloadYouTube(provider, format),
          ),
        ],
      TikTokMediaContent(:final post) when post.isVideo => [
          VideoDownloadOptions(
            post: post,
            isDownloading: provider.isDownloading,
            onDownload: (quality) => _downloadVideo(provider, quality),
          ),
        ],
      TikTokMediaContent(:final post) => [
          ImageGalleryGrid(
            images: post.images,
            selectedIndices: provider.selectedImageIndices,
            onToggle: provider.toggleImageSelection,
            onSelectAll: provider.selectAllImages,
            onDeselectAll: provider.deselectAllImages,
            isDownloading: provider.isDownloading,
            onDownload: () => _downloadImages(provider),
          ),
        ],
    };
  }
}
