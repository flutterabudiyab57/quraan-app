import 'package:dio/dio.dart';

/// Single Dio instance for the mp3quran v3 API.
/// No auth, plain GET. Keep timeouts short: the UI shows a retry on failure.
Dio buildMp3QuranDio() {
  return Dio(
    BaseOptions(
      baseUrl: 'https://mp3quran.net/api/v3/',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      queryParameters: const {'language': 'ar'},
      responseType: ResponseType.json,
    ),
  );
}
