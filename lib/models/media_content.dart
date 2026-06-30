import 'package:tiktok_downloader/models/tiktok_post.dart';
import 'package:tiktok_downloader/models/youtube_video.dart';

enum MediaSource { tiktok, youtube }

sealed class MediaContent {
  const MediaContent();

  MediaSource get source;
  String get id;
  String get title;
  String get cover;
  String get authorLabel;
  String get authorName;
}

class TikTokMediaContent extends MediaContent {
  const TikTokMediaContent(this.post);

  final TikTokPost post;

  @override
  MediaSource get source => MediaSource.tiktok;

  @override
  String get id => post.id;

  @override
  String get title => post.title;

  @override
  String get cover => post.cover;

  @override
  String get authorLabel => '@${post.author.uniqueId}';

  @override
  String get authorName => post.author.nickname;
}

class YouTubeMediaContent extends MediaContent {
  const YouTubeMediaContent(this.video);

  final YouTubeVideo video;

  @override
  MediaSource get source => MediaSource.youtube;

  @override
  String get id => video.id;

  @override
  String get title => video.title;

  @override
  String get cover => video.thumbnailUrl;

  @override
  String get authorLabel => video.channelName;

  @override
  String get authorName => video.channelName;
}
