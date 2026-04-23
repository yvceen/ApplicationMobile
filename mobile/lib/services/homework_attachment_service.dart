import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/models/homework_item.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class HomeworkAttachmentService {
  HomeworkAttachmentService({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<void> openAttachment({
    required String token,
    required HomeworkAttachmentItem attachment,
  }) async {
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    final path = attachment.downloadPath.startsWith('/') ? attachment.downloadPath : '/${attachment.downloadPath}';
    final uri = Uri.parse('$base$path');

    if (kDebugMode) {
      debugPrint('Homework attachment download url: $uri');
    }

    final response = await _httpClient.get(
      uri,
      headers: <String, String>{
        'Accept': '*/*',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('attachment_download_failed');
    }

    final directory = await getTemporaryDirectory();
    final safeName = (attachment.name.isNotEmpty ? attachment.name : 'attachment-${attachment.id}')
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final file = File('${directory.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(response.bodyBytes, flush: true);

    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      throw Exception(result.message);
    }
  }
}
