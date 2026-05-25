import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/search_result.dart';
import '../models/lesson.dart';

class ApiService {
  static const String _host = 'ruz.fa.ru';
  static const String _proxyBase = 'http://localhost:3000';
  static final DateFormat _fmt = DateFormat('yyyy.MM.dd');

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  ));

  Uri _buildUri(String path, Map<String, String> params) {
    if (kIsWeb) {
      return Uri.parse('$_proxyBase/$path').replace(queryParameters: params);
    }
    return Uri.https(_host, '/api/$path', params);
  }

  Future<List<SearchResult>> search(String term, String type) async {
    if (term.trim().isEmpty) return [];
    try {
      final uri = _buildUri('search', {'term': term, 'type': type});
      final response = await _dio.getUri(uri);
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => SearchResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<Lesson>> getSchedule({
    required String type,
    required String id,
    required DateTime start,
    required DateTime end,
  }) async {
    try {
      final uri = _buildUri('schedule/$type/$id', {
        'start': _fmt.format(start),
        'finish': _fmt.format(end),
      });
      final response = await _dio.getUri(uri);
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((e) => Lesson.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
