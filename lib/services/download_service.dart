import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum DownloadMediaType { video, image }

class DownloadResult {
  const DownloadResult({required this.savedPaths, required this.savedToGallery});

  final List<String> savedPaths;
  final bool savedToGallery;
}

class DownloadService {
  DownloadService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<bool> requestPermissions(DownloadMediaType type) async {
    if (kIsWeb) return true;
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    final permissions = <Permission>[
      if (type == DownloadMediaType.video) Permission.videos,
      if (type == DownloadMediaType.image) Permission.photos,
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
        receiveTimeout: const Duration(minutes: 5),
      ),
    );

    if (kIsWeb) {
      throw Exception(
        'Web preview only — install Android Studio to build and run on Android.',
      );
    }

    if (mediaType == DownloadMediaType.video) {
      await Gal.putVideo(filePath, album: 'TikTok Downloads');
    } else {
      await Gal.putImage(filePath, album: 'TikTok Downloads');
    }

    return DownloadResult(savedPaths: [filePath], savedToGallery: true);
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

      await _dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress?.call(i + 1, indices.length, received / total);
          }
        },
        options: Options(
          headers: {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36',
          },
          receiveTimeout: const Duration(minutes: 3),
        ),
      );

      await Gal.putImage(filePath, album: 'TikTok Downloads');
      savedPaths.add(filePath);
    }

    return DownloadResult(savedPaths: savedPaths, savedToGallery: true);
  }
}
