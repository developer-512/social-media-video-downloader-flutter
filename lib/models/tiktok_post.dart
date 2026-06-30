class TikTokAuthor {
  const TikTokAuthor({
    required this.uniqueId,
    required this.nickname,
    this.avatar,
  });

  final String uniqueId;
  final String nickname;
  final String? avatar;

  factory TikTokAuthor.fromJson(Map<String, dynamic> json) {
    return TikTokAuthor(
      uniqueId: json['unique_id'] as String? ?? '',
      nickname: json['nickname'] as String? ?? 'Unknown',
      avatar: json['avatar'] as String?,
    );
  }
}

enum TikTokMediaType { video, imageSlideshow }

class TikTokVideoOptions {
  const TikTokVideoOptions({
    this.hdNoWatermark,
    this.noWatermark,
    this.withWatermark,
  });

  final String? hdNoWatermark;
  final String? noWatermark;
  final String? withWatermark;

  bool get hasAny =>
      hdNoWatermark != null || noWatermark != null || withWatermark != null;
}

class TikTokPost {
  const TikTokPost({
    required this.id,
    required this.title,
    required this.cover,
    required this.author,
    required this.mediaType,
    required this.videoOptions,
    required this.images,
    this.duration,
    this.musicTitle,
  });

  final String id;
  final String title;
  final String cover;
  final TikTokAuthor author;
  final TikTokMediaType mediaType;
  final TikTokVideoOptions videoOptions;
  final List<String> images;
  final int? duration;
  final String? musicTitle;

  bool get isVideo => mediaType == TikTokMediaType.video;
  bool get isImageSlideshow => mediaType == TikTokMediaType.imageSlideshow;

  factory TikTokPost.fromApiData(Map<String, dynamic> data) {
    final imagesRaw = data['images'];
    final images = <String>[];
    if (imagesRaw is List) {
      for (final item in imagesRaw) {
        if (item is String && item.isNotEmpty) {
          images.add(item);
        }
      }
    }

    final hasVideo =
        (data['play'] as String?)?.isNotEmpty == true ||
        (data['hdplay'] as String?)?.isNotEmpty == true ||
        (data['wmplay'] as String?)?.isNotEmpty == true;

    final mediaType = images.isNotEmpty && !hasVideo
        ? TikTokMediaType.imageSlideshow
        : TikTokMediaType.video;

    return TikTokPost(
      id: data['id']?.toString() ?? '',
      title: data['title'] as String? ?? '',
      cover: data['cover'] as String? ?? data['origin_cover'] as String? ?? '',
      author: TikTokAuthor.fromJson(
        data['author'] as Map<String, dynamic>? ?? {},
      ),
      mediaType: mediaType,
      videoOptions: TikTokVideoOptions(
        hdNoWatermark: _nonEmpty(data['hdplay']),
        noWatermark: _nonEmpty(data['play']),
        withWatermark: _nonEmpty(data['wmplay']),
      ),
      images: images,
      duration: data['duration'] as int?,
      musicTitle: data['music_info'] is Map
          ? (data['music_info'] as Map)['title'] as String?
          : data['music'] as String?,
    );
  }

  static String? _nonEmpty(dynamic value) {
    if (value is String && value.isNotEmpty) return value;
    return null;
  }
}
