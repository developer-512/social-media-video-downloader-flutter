import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tiktok_downloader/models/youtube_video.dart';
import 'package:tiktok_downloader/services/video_merge_service.dart';

enum DownloadMediaType { video, image, audio }

class DownloadResult {
  const DownloadResult({
    required this.savedPaths,
    required this.savedToGallery,
    this.message,
  });

  final List<String> savedPaths;
  final bool savedToGallery;
  final String? message;
}

class DownloadService {
  DownloadService({
    Dio? dio,
    VideoMergeService? mergeService,
  })  : _dio = dio ?? Dio(),
        _mergeService = mergeService ?? VideoMergeService();

  final Dio _dio;
  final VideoMergeService _mergeService;
  static const _albumName = 'Media Downloads';

  Future<bool> requestPermissions(DownloadMediaType type) async {
    if (kIsWeb) return true;
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    final permissions = <Permission>[
      if (type == DownloadMediaType.video) Permission.videos,
      if (type == DownloadMediaType.image) Permission.photos,
      if (type == DownloadMediaType.audio) Permission.audio,
      Permission.storage,
    ];

    for (final permission in permissions) {
      final status = await permission.status;
      if (status.isGranted) continue;
      if (status.isPermanentlyDenied) return false;
      final result = await permission.request();
      if (result.isGranted) continue;
    }

    return true;
  }

  Future<DownloadResult> downloadFile({
    required String url,
    required String fileName,
    required DownloadMediaType mediaType,
    void Function(double progress)? onProgress,
  }) async {
    final hasPermission = await requestPermissions(mediaType);
    if (!hasPermission) {
      throw Exception('Storage permission is required to save downloads.');
    }

    final directory = await getTemporaryDirectory();
    final safeName = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final filePath = '${directory.path}/$safeName';

    await _downloadToPath(
      url: url,
      filePath: filePath,
      onProgress: onProgress,
    );

    if (kIsWeb) {
      throw Exception(
        'Web preview only — install Android Studio to build and run on Android.',
      );
    }

    switch (mediaType) {
      case DownloadMediaType.video:
        await Gal.putVideo(filePath, album: _albumName);
        return DownloadResult(savedPaths: [filePath], savedToGallery: true);
      case DownloadMediaType.image:
        await Gal.putImage(filePath, album: _albumName);
        return DownloadResult(savedPaths: [filePath], savedToGallery: true);
      case DownloadMediaType.audio:
        final downloadsDir = await getDownloadsDirectory();
        final targetDir = downloadsDir ?? directory;
        final audioPath = '${targetDir.path}/$safeName';
        await File(filePath).copy(audioPath);
        return DownloadResult(
          savedPaths: [audioPath],
          savedToGallery: false,
          message: 'Saved to Downloads',
        );
    }
  }

  Future<DownloadResult> downloadYouTubeFormat({
    required YouTubeFormat format,
    required String baseName,
    void Function(double progress)? onProgress,
  }) async {
    if (format.type == YouTubeFormatType.separate) {
      return _downloadSeparateStreams(
        format: format,
        baseName: baseName,
        onProgress: onProgress,
      );
    }

    final mediaType = format.type == YouTubeFormatType.audio
        ? DownloadMediaType.audio
        : DownloadMediaType.video;

    return downloadFile(
      url: format.downloadUrl,
      fileName: '$baseName.${format.extension}',
      mediaType: mediaType,
      onProgress: onProgress,
    );
  }

  Future<DownloadResult> _downloadSeparateStreams({
    required YouTubeFormat format,
    required String baseName,
    void Function(double progress)? onProgress,
  }) async {
    final hasPermission = await requestPermissions(DownloadMediaType.video);
    if (!hasPermission) {
      throw Exception('Storage permission is required to save downloads.');
    }

    if (kIsWeb) {
      throw Exception(
        'Web preview only — install Android Studio to build and run on Android.',
      );
    }

    final videoUrl = format.videoUrl;
    final audioUrl = format.audioUrl;
    if (videoUrl == null || audioUrl == null) {
      throw Exception('This quality option is not available.');
    }

    final directory = await getTemporaryDirectory();
    final videoExt = format.videoExtension ?? 'mp4';
    final audioExt = format.audioExtension ?? 'm4a';
    final videoPath = '${directory.path}/${baseName}_video.$videoExt';
    final audioPath = '${directory.path}/${baseName}_audio.$audioExt';
    final outputPath = '${directory.path}/$baseName.mp4';

    await _downloadToPath(
      url: videoUrl,
      filePath: videoPath,
      onProgress: (value) => onProgress?.call(value * 0.4),
    );
    await _downloadToPath(
      url: audioUrl,
      filePath: audioPath,
      onProgress: (value) => onProgress?.call(0.4 + value * 0.35),
    );

    onProgress?.call(0.78);
    await _mergeService.mergeVideoAndAudio(
      videoPath: videoPath,
      audioPath: audioPath,
      outputPath: outputPath,
      transcodeVideo: format.needsVideoTranscode,
    );
    onProgress?.call(0.95);

    await Gal.putVideo(outputPath, album: _albumName);
    onProgress?.call(1);

    return DownloadResult(savedPaths: [outputPath], savedToGallery: true);
  }

  Future<DownloadResult> downloadMultipleImages({
    required List<String> urls,
    required String baseName,
    required Set<int> selectedIndices,
    void Function(int current, int total, double progress)? onProgress,
  }) async {
    final hasPermission = await requestPermissions(DownloadMediaType.image);
    if (!hasPermission) {
      throw Exception('Storage permission is required to save downloads.');
    }

    if (kIsWeb) {
      throw Exception(
        'Web preview only — install Android Studio to build and run on Android.',
      );
    }

    final indices = selectedIndices.toList()..sort();
    final savedPaths = <String>[];
    final directory = await getTemporaryDirectory();

    for (var i = 0; i < indices.length; i++) {
      final index = indices[i];
      final url = urls[index];
      final fileName = '${baseName}_${index + 1}.jpg';
      final safeName = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
      final filePath = '${directory.path}/$safeName';

      await _downloadToPath(
        url: url,
        filePath: filePath,
        onProgress: (progress) {
          onProgress?.call(i + 1, indices.length, progress);
        },
      );

      await Gal.putImage(filePath, album: _albumName);
      savedPaths.add(filePath);
    }

    return DownloadResult(savedPaths: savedPaths, savedToGallery: true);
  }

  Future<void> _downloadToPath({
    required String url,
    required String filePath,
    void Function(double progress)? onProgress,
  }) async {
    await _dio.download(
      url,
      filePath,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
      options: Options(
        headers: {
          'User-Agent': 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36',
        },
        receiveTimeout: const Duration(minutes: 15),
      ),
    );
  }
}
