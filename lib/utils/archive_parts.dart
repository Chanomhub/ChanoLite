import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:chanolite/constants/app_config.dart';

final RegExp splitPartPattern =
    RegExp(r'\.(?:7z|zip|rar)\.\d{3}$', caseSensitive: false);

/// True when the URL points at one volume of a split archive (e.g. Game.7z.002).
bool isSplitArchiveUrl(String url) {
  final path = url.split('?').first.split('#').first;
  return splitPartPattern.hasMatch(path);
}

/// File name of the URL's last path segment, decoded.
String fileNameFromUrl(String url) {
  final segments = Uri.parse(url).pathSegments.where((s) => s.isNotEmpty);
  if (segments.isEmpty) return 'download';
  return Uri.decodeComponent(segments.last);
}

/// "RJ01657059.7z.001" → "RJ01657059.7z"; null when the URL is not a part.
String? archiveBaseNameFromPartUrl(String url) {
  if (!isSplitArchiveUrl(url)) return null;
  return fileNameFromUrl(url)
      .replaceFirst(RegExp(r'\.\d{3}$', caseSensitive: false), '');
}

/// Resolve every part of a split archive from the public download file API.
/// Falls back to the clicked URL alone when the API is unavailable.
Future<List<String>> fetchArchivePartUrls(String url, String? downloadId) async {
  if (!isSplitArchiveUrl(url) || downloadId == null || downloadId.isEmpty) {
    return [url];
  }
  try {
    final res = await http
        .get(Uri.parse('${AppConfig.apiBaseUrl}/api/downloads/file/$downloadId'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return [url];
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = (body['data'] ?? body) as Map<String, dynamic>;
    final rawParts = data['parts'];
    if (rawParts is! List) return [url];
    final urls = rawParts
        .map((p) => (p is Map ? p['fullUrl'] : null))
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toList();
    return urls.length > 1 ? urls : [url];
  } catch (_) {
    return [url];
  }
}
