import 'package:flutter/foundation.dart';
import 'package:tiktok_downloader/models/media_content.dart';
import 'package:tiktok_downloader/models/tiktok_post.dart';
import 'package:tiktok_downloader/models/youtube_video.dart';
import 'package:tiktok_downloader/services/download_service.dart';
import 'package:tiktok_downloader/services/tiktok_api_service.dart';
import 'package:tiktok_downloader/services/url_detector.dart';
import 'package:tiktok_downloader/services/youtube_api_service.dart';

enum AppStatus { idle, loading, success, error, downloading }

enum VideoQuality { hdNoWatermark, noWatermark, withWatermark }

class MediaProvider extends ChangeNotifier {
  MediaProvider({
    TikTokApiService? apiService,
    YouTubeApiService? youtubeApiService,
    DownloadService? downloadService,
  })  : _apiService = apiService ?? TikTokApiService(),
        _youtubeApiService = youtubeApiService ?? YouTubeApiService(),
        _downloadService = downloadService ?? DownloadService();

  final TikTokApiService _apiService;
  final YouTubeApiService _youtubeApiService;
  final DownloadService _downloadService;

  AppStatus _status = AppStatus.idle;
  MediaContent? _content;
  String? _errorMessage;
  double _downloadProgress = 0;
  String _downloadLabel = '';
  String? _lastDownloadMessage;
  final Set<int> _selectedImageIndices = {};

  AppStatus get status => _status;
  MediaContent? get content => _content;
  TikTokPost? get post =>
      _content is TikTokMediaContent ? (_content! as TikTokMediaContent).post : null;
  YouTubeVideo? get youtubeVideo =>
      _content is YouTubeMediaContent ? (_content! as YouTubeMediaContent).video : null;
  String? get errorMessage => _errorMessage;
  double get downloadProgress => _downloadProgress;
  String get downloadLabel => _downloadLabel;
  String? get lastDownloadMessage => _lastDownloadMessage;
  Set<int> get selectedImageIndices => Set.unmodifiable(_selectedImageIndices);

  bool get isLoading => _status == AppStatus.loading;
  bool get isDownloading => _status == AppStatus.downloading;
  bool get hasContent => _content != null;
  bool get hasPost => hasContent;

  void clearPost() {
    _content = null;
    _errorMessage = null;
    _status = AppStatus.idle;
    _selectedImageIndices.clear();
    _lastDownloadMessage = null;
    notifyListeners();
  }

  Future<void> fetchPost(String input) async {
    if (input.trim().isEmpty) {
      _setError('Please paste a TikTok or YouTube link first.');
      return;
    }

    final platform = UrlDetector.detect(input);
    if (platform == DetectedPlatform.unknown) {
      _setError('Please enter a valid TikTok or YouTube link.');
      return;
    }

    _status = AppStatus.loading;
    _errorMessage = null;
    _content = null;
    _selectedImageIndices.clear();
    _lastDownloadMessage = null;
    notifyListeners();

    try {
      if (platform == DetectedPlatform.youtube) {
        final video = await _youtubeApiService.fetchVideo(input);
        _content = YouTubeMediaContent(video);
      } else {
        final result = await _apiService.fetchPost(input);
        _content = TikTokMediaContent(result);
        if (result.isImageSlideshow) {
          _selectedImageIndices.addAll(
            List.generate(result.images.length, (index) => index),
          );
        }
      }
      _status = AppStatus.success;
    } on TikTokApiException catch (e) {
      _setError(e.message);
    } on YouTubeApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Something went wrong. Check your connection and try again.');
    }

    notifyListeners();
  }

  void toggleImageSelection(int index) {
    if (_selectedImageIndices.contains(index)) {
      _selectedImageIndices.remove(index);
    } else {
      _selectedImageIndices.add(index);
    }
    notifyListeners();
  }

  void selectAllImages() {
    final images = post?.images ?? [];
    _selectedImageIndices
      ..clear()
      ..addAll(List.generate(images.length, (i) => i));
    notifyListeners();
  }

  void deselectAllImages() {
    _selectedImageIndices.clear();
    notifyListeners();
  }

  Future<bool> downloadVideo(VideoQuality quality) async {
    final tiktokPost = post;
    if (tiktokPost == null) return false;

    final url = switch (quality) {
      VideoQuality.hdNoWatermark => tiktokPost.videoOptions.hdNoWatermark,
      VideoQuality.noWatermark => tiktokPost.videoOptions.noWatermark,
      VideoQuality.withWatermark => tiktokPost.videoOptions.withWatermark,
    };

    if (url == null) {
      _setError('This quality option is not available for this video.');
      notifyListeners();
      return false;
    }

    final label = switch (quality) {
      VideoQuality.hdNoWatermark => 'HD (no watermark)',
      VideoQuality.noWatermark => 'Standard (no watermark)',
      VideoQuality.withWatermark => 'With watermark',
    };

    return _runDownload(
      label: 'Downloading $label…',
      task: () => _downloadService.downloadFile(
        url: url,
        fileName: 'tiktok_${tiktokPost.id}.mp4',
        mediaType: DownloadMediaType.video,
        onProgress: _updateProgress,
      ),
    );
  }

  Future<bool> downloadYouTubeFormat(YouTubeFormat format) async {
    final video = youtubeVideo;
    if (video == null) return false;

    return _runDownload(
      label: 'Downloading ${format.label}…',
      task: () => _downloadService.downloadYouTubeFormat(
        format: format,
        baseName: 'youtube_${video.id}_${format.id}',
        onProgress: _updateProgress,
      ),
    );
  }

  Future<bool> downloadSelectedImages() async {
    final tiktokPost = post;
    if (tiktokPost == null || _selectedImageIndices.isEmpty) {
      _setError('Select at least one image to download.');
      notifyListeners();
      return false;
    }

    return _runDownload(
      label: 'Downloading ${_selectedImageIndices.length} image(s)…',
      task: () => _downloadService.downloadMultipleImages(
        urls: tiktokPost.images,
        baseName: 'tiktok_${tiktokPost.id}',
        selectedIndices: _selectedImageIndices,
        onProgress: (current, total, progress) {
          _downloadProgress = ((current - 1) + progress) / total;
          _downloadLabel = 'Downloading image $current of $total…';
          notifyListeners();
        },
      ),
    );
  }

  Future<bool> _runDownload({
    required String label,
    required Future<DownloadResult> Function() task,
  }) async {
    _status = AppStatus.downloading;
    _downloadProgress = 0;
    _downloadLabel = label;
    _errorMessage = null;
    _lastDownloadMessage = null;
    notifyListeners();

    try {
      final result = await task();
      _status = AppStatus.success;
      _downloadProgress = 1;
      _downloadLabel = result.message ?? 'Saved to gallery';
      _lastDownloadMessage = result.message;
      notifyListeners();
      return true;
    } catch (e) {
      _status = AppStatus.success;
      _setError(e.toString().replaceFirst('Exception: ', ''));
      notifyListeners();
      return false;
    }
  }

  void _updateProgress(double value) {
    _downloadProgress = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _status = AppStatus.error;
  }

  @override
  void dispose() {
    _apiService.dispose();
    _youtubeApiService.dispose();
    super.dispose();
  }
}
