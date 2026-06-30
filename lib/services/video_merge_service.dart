import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_video/return_code.dart';

class VideoMergeService {
  Future<void> mergeVideoAndAudio({
    required String videoPath,
    required String audioPath,
    required String outputPath,
    required bool transcodeVideo,
  }) async {
    if (!await File(videoPath).exists()) {
      throw Exception('Video download failed.');
    }
    if (!await File(audioPath).exists()) {
      throw Exception('Audio download failed.');
    }

    final video = _quote(videoPath);
    final audio = _quote(audioPath);
    final output = _quote(outputPath);

    final command = transcodeVideo
        ? '-y -i $video -i $audio -map 0:v:0 -map 1:a:0 -c:v libx264 -preset ultrafast -crf 23 -c:a aac -movflags +faststart $output'
        : '-y -i $video -i $audio -map 0:v:0 -map 1:a:0 -c:v copy -c:a aac -movflags +faststart $output';

    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();
    if (!ReturnCode.isSuccess(returnCode) || !await File(outputPath).exists()) {
      final logs = await session.getOutput();
      throw Exception(
        logs?.trim().isNotEmpty == true
            ? 'Could not merge video and audio.'
            : 'Could not merge video and audio.',
      );
    }
  }

  String _quote(String path) => '"${path.replaceAll('"', r'\"')}"';
}
