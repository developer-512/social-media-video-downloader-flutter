import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tiktok_downloader/core/constants.dart';
import 'package:tiktok_downloader/models/tiktok_post.dart';

class TikTokApiException implements Exception {
  TikTokApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TikTokApiService {
  TikTokApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final _urlPattern = RegExp(
    r'(https?://)?(www\.|vm\.|vt\.|m\.)?tiktok\.com/[^\s]+|^\d{15,25}$',
    caseSensitive: false,
  );

  String? extractUrl(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    final match = _urlPattern.firstMatch(trimmed);
    if (match != null) return match.group(0);

    final uriMatch = RegExp(r'https?://\S+').firstMatch(trimmed);
    return uriMatch?.group(0);
  }

  bool isValidTikTokInput(String input) {
    final url = extractUrl(input);
    if (url == null) return false;
    return _urlPattern.hasMatch(url) ||
        RegExp(r'^\d{15,25}$').hasMatch(url.trim());
  }

  Future<TikTokPost> fetchPost(String input) async {
    final url = extractUrl(input);
    if (url == null || !isValidTikTokInput(input)) {
      throw TikTokApiException('Please enter a valid TikTok share link.');
    }

    final uri = Uri.parse(AppConstants.apiBaseUrl).replace(
      queryParameters: {'url': url, 'hd': '1'},
    );

    final response = await _client
        .get(
          uri,
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != 200) {
      throw TikTokApiException(
        'Server error (${response.statusCode}). Please try again.',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final code = body['code'];
    if (code != 0) {
      throw TikTokApiException(
        body['msg'] as String? ?? 'Could not fetch this TikTok post.',
      );
    }

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw TikTokApiException('No media found for this link.');
    }

    return TikTokPost.fromApiData(data);
  }

  void dispose() => _client.close();
}
