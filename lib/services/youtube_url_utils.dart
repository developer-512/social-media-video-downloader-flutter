/// Normalizes YouTube / Shorts URLs so video IDs parse reliably.
abstract final class YouTubeUrlUtils {
  static final _videoIdPattern = RegExp(r'^[a-zA-Z0-9_-]{11}$');
  static final _idFromUrlPattern = RegExp(
    r'(?:youtube\.com/(?:shorts/|watch\?v=|embed/|live/)|youtu\.be/)([a-zA-Z0-9_-]{11})',
    caseSensitive: false,
  );

  static String? extractVideoId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    if (_videoIdPattern.hasMatch(trimmed)) return trimmed;

    final url = _extractHttpUrl(trimmed) ?? trimmed;
    final match = _idFromUrlPattern.firstMatch(url);
    if (match != null) return match.group(1);

    return null;
  }

  static String? _extractHttpUrl(String input) {
    final match = RegExp(r'https?://\S+').firstMatch(input);
    return match?.group(0);
  }

  static bool isYouTubeInput(String input) => extractVideoId(input) != null;

  static bool isShortsUrl(String input) {
    final lower = input.toLowerCase();
    return lower.contains('/shorts/') || lower.contains('youtube.com/shorts');
  }

  static String canonicalWatchUrl(String videoId) {
    return 'https://www.youtube.com/watch?v=$videoId';
  }
}
