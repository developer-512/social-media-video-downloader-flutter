import 'package:tiktok_downloader/services/youtube_url_utils.dart';

enum DetectedPlatform { tiktok, youtube, unknown }

abstract final class UrlDetector {
  static final _tiktokPattern = RegExp(
    r'(https?://)?(www\.|vm\.|vt\.|m\.)?tiktok\.com/[^\s]+|^\d{15,25}$',
    caseSensitive: false,
  );

  static String? extractUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final uriMatch = RegExp(r'https?://\S+').firstMatch(trimmed);
    if (uriMatch != null) return uriMatch.group(0);

    if (_tiktokPattern.hasMatch(trimmed)) return trimmed;
    return trimmed;
  }

  static DetectedPlatform detect(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return DetectedPlatform.unknown;

    if (YouTubeUrlUtils.isYouTubeInput(trimmed)) {
      return DetectedPlatform.youtube;
    }

    final url = extractUrl(trimmed) ?? trimmed;
    if (_tiktokPattern.hasMatch(url)) return DetectedPlatform.tiktok;

    return DetectedPlatform.unknown;
  }
}
