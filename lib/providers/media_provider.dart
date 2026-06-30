import 'package:flutter/foundation.dart';
import 'package:tiktok_downloader/models/tiktok_post.dart';
import 'package:tiktok_downloader/services/download_service.dart';
import 'package:tiktok_downloader/services/tiktok_api_service.dart';

enum AppStatus { idle, loading, success, error, downloading }

enum VideoQuality { hdNoWatermark, noWatermark, withWatermark }

class MediaProvider extends ChangeNotifier {
  MediaProvider({
    TikTokApiService? apiService,
    DownloadService? downloadService,
  })  : _apiService = apiService ?? TikTokApiService(),
        _downloadService = downloadService ?? DownloadService();

  final TikTokApiService _apiService;
  final DownloadService _downloadService;

  AppStatus _status = AppStatus.idle;
  TikTokPost? _post;
  String? _errorMessage;
  double _downloadProgress = 0;
  String _downloadLabel = '';
  final Set<int> _selectedImageIndices = {};

  AppStatus get status => _status;
  TikTokPost? get post => _post;
  String? get errorMessage => _errorMessage;
  double get downloadProgress => _downloadProgress;
  String get downloadLabel => _downloadLabel;
  Set<int> get selectedImageIndices => Set.unmodifiable(_selectedImageIndices);

  bool get isLoading => _status == AppStatus.loading;
  bool get isDownloading => _status == AppStatus.downloading;
  bool get hasPost => _post != null;

  void clearPost() {
    _post = null;
    _errorMessage = null;
    _status = AppStatus.idle;
    _selectedImageIndices.clear();
    notifyListeners();
  }

  Future<void> fetchPost(String input) async {
    if (input.trim().isEmpty) {
      _setError('Please paste a TikTok link first.');
      return;
    }

    _status = AppStatus.loading;
    _errorMessage = null;
    _post = null;
    _selectedImageIndices.clear();
    notifyListeners();

    try {
      final result = await _apiService.fetchPost(input);
      _post = result;
      if (result.isImageSlideshow) {
        _selectedImageIndices.addAll(
          List.generate(result.images.length, (index) => index),
        );
      }
      _status = AppStatus.success;
    } on TikTokApiException catch (e) {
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
    final images = _post?.images ?? [];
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
    final post = _post;
    if (post == null) return false;

    final url = switch (quality) {
      VideoQuality.hdNoWatermark => post.videoOptions.hdNoWatermark,
      VideoQuality.noWatermark => post.videoOptions.noWatermark,
      VideoQuality.withWatermark => post.videoOptions.withWatermark,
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
        fileName: 'tiktok_${post.id}.mp4',
        mediaType: DownloadMediaType.video,
        onProgress: _updateProgress,
      ),
    );
  }

  Future<bool> downloadSelectedImages() async {
    final post = _post;
    if (post == null || _selectedImageIndices.isEmpty) {
      _setError('Select at least one image to download.');
      notifyListeners();
      return false;
    }

    return _runDownload(
      label: 'Downloading ${_selectedImageIndices.length} image(s)…',
      task: () => _downloadService.downloadMultipleImages(
        urls: post.images,
        baseName: 'tiktok_${post.id}',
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
    notifyListeners();

    try {
      await task();
      _status = AppStatus.success;
      _downloadProgress = 1;
      _downloadLabel = 'Saved to gallery';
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
    super.dispose();
  }
}
