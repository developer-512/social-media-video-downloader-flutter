import 'package:tiktok_downloader/models/youtube_video.dart';
import 'package:tiktok_downloader/services/youtube_url_utils.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class YouTubeApiException implements Exception {
  YouTubeApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class YouTubeApiService {
  YouTubeApiService({YoutubeExplode? youtube}) : _youtube = youtube ?? YoutubeExplode();

  final YoutubeExplode _youtube;

  bool isValidYouTubeInput(String input) => YouTubeUrlUtils.isYouTubeInput(input);

  Future<YouTubeVideo> fetchVideo(String input) async {
    final videoId = YouTubeUrlUtils.extractVideoId(input);
    if (videoId == null) {
      throw YouTubeApiException('Please enter a valid YouTube or Shorts link.');
    }

    try {
      final id = VideoId(videoId);
      final video = await _youtube.videos.get(id);
      final manifest = await _youtube.videos.streams.getManifest(
        id,
        ytClients: [
          YoutubeApiClient.ios,
          YoutubeApiClient.androidVr,
          YoutubeApiClient.androidSdkless,
        ],
      );

      final formats = _buildFormats(manifest);
      if (formats.isEmpty) {
        throw YouTubeApiException('No downloadable streams found for this video.');
      }

      return YouTubeVideo(
        id: video.id.value,
        title: video.title,
        thumbnailUrl: video.thumbnails.highResUrl,
        channelName: video.author,
        duration: video.duration ?? Duration.zero,
        isShort: YouTubeUrlUtils.isShortsUrl(input),
        formats: formats,
      );
    } on VideoUnavailableException {
      throw YouTubeApiException('This video is unavailable or private.');
    } on YouTubeApiException {
      rethrow;
    } catch (_) {
      throw YouTubeApiException('Could not fetch this YouTube video. Try again.');
    }
  }

  List<YouTubeFormat> _buildFormats(StreamManifest manifest) {
    final formats = <YouTubeFormat>[];

    final audioStreams = manifest.audioOnly.toList()
      ..sort((a, b) => b.bitrate.compareTo(a.bitrate));
    final bestAudio = audioStreams
            .where((stream) => stream.container == StreamContainer.mp4)
            .firstOrNull ??
        (audioStreams.isNotEmpty ? audioStreams.first : null);

    if (bestAudio != null) {
      formats.add(
        YouTubeFormat(
          id: 'audio',
          label: 'Audio · MP3',
          subtitle:
              '${bestAudio.bitrate.kiloBitsPerSecond.round()} kbps · AAC',
          type: YouTubeFormatType.audio,
          downloadUrl: bestAudio.url.toString(),
          extension: 'm4a',
        ),
      );
    }

    final muxed = manifest.muxed.sortByVideoQuality();
    for (final stream in muxed) {
      formats.add(
        YouTubeFormat(
          id: 'muxed_${stream.qualityLabel}',
          label: '${stream.qualityLabel} · Video',
          subtitle: 'Video + audio · H.264',
          type: YouTubeFormatType.muxed,
          downloadUrl: stream.url.toString(),
          extension: 'mp4',
        ),
      );
    }

    if (manifest.videoOnly.isNotEmpty && bestAudio != null) {
      final muxedHeights =
          muxed.map((stream) => stream.videoResolution.height).toSet();
      final heights = manifest.videoOnly
          .map((stream) => stream.videoResolution.height)
          .where((height) => !muxedHeights.contains(height))
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a));

      for (final height in heights) {
        final stream = _pickVideoStream(manifest.videoOnly, height);
        if (stream == null) continue;

        final h264 = _isH264(stream.videoCodec);
        final label = stream.qualityLabel;
        formats.add(
          YouTubeFormat(
            id: 'hq_${stream.qualityLabel}',
            label: '$label · HD',
            subtitle: h264
                ? 'Video + audio · H.264 · Phone compatible'
                : 'Video + audio · Converted for your phone',
            type: YouTubeFormatType.separate,
            downloadUrl: stream.url.toString(),
            videoUrl: stream.url.toString(),
            audioUrl: bestAudio.url.toString(),
            extension: 'mp4',
            videoExtension: stream.container == StreamContainer.mp4 ? 'mp4' : 'webm',
            audioExtension: bestAudio.container == StreamContainer.mp4 ? 'm4a' : 'webm',
            needsVideoTranscode: !h264 || stream.container != StreamContainer.mp4,
          ),
        );
      }
    }

    formats.sort((a, b) {
      int rank(YouTubeFormat format) => switch (format.type) {
            YouTubeFormatType.audio => 0,
            YouTubeFormatType.muxed => 1,
            YouTubeFormatType.separate => 2,
          };
      final typeCompare = rank(a).compareTo(rank(b));
      if (typeCompare != 0) return typeCompare;
      return b.label.compareTo(a.label);
    });

    return formats;
  }

  VideoOnlyStreamInfo? _pickVideoStream(
    Iterable<VideoOnlyStreamInfo> streams,
    int height,
  ) {
    final candidates = streams
        .where((stream) => stream.videoResolution.height == height)
        .toList();
    if (candidates.isEmpty) return null;

    final h264Mp4 = candidates
        .where(
          (stream) =>
              stream.container == StreamContainer.mp4 && _isH264(stream.videoCodec),
        )
        .toList()
      ..sort((a, b) => b.bitrate.compareTo(a.bitrate));
    if (h264Mp4.isNotEmpty) return h264Mp4.first;

    final mp4 = candidates
        .where((stream) => stream.container == StreamContainer.mp4)
        .toList()
      ..sort((a, b) => b.bitrate.compareTo(a.bitrate));
    if (mp4.isNotEmpty) return mp4.first;

    candidates.sort((a, b) => b.bitrate.compareTo(a.bitrate));
    return candidates.first;
  }

  bool _isH264(String codec) {
    final lower = codec.toLowerCase();
    return lower.contains('avc') || lower.contains('h264') || lower.contains('mp4v');
  }

  void dispose() => _youtube.close();
}
