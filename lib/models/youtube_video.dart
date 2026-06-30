enum YouTubeFormatType { muxed, separate, audio }

class YouTubeFormat {
  const YouTubeFormat({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.type,
    required this.downloadUrl,
    this.videoUrl,
    this.audioUrl,
    this.extension = 'mp4',
    this.videoExtension,
    this.audioExtension,
    this.needsVideoTranscode = false,
  });

  final String id;
  final String label;
  final String subtitle;
  final YouTubeFormatType type;
  final String downloadUrl;
  final String? videoUrl;
  final String? audioUrl;
  final String extension;
  final String? videoExtension;
  final String? audioExtension;
  final bool needsVideoTranscode;
}

class YouTubeVideo {
  const YouTubeVideo({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.channelName,
    required this.duration,
    required this.isShort,
    required this.formats,
  });

  final String id;
  final String title;
  final String thumbnailUrl;
  final String channelName;
  final Duration duration;
  final bool isShort;
  final List<YouTubeFormat> formats;

  bool get hasFormats => formats.isNotEmpty;
}
