import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import 'localization_service.dart';
import 'mock_data.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();
  factory ApiService() => instance;
  ApiService._internal();

  static const String baseUrl = 'http://localhost:8080/api/v1';

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept-Language': LocalizationService.instance.currentLanguage,
  };

  Future<List<EventItem>> fetchEvents({
    String? cityId,
    String? categoryId,
    String? keyword,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (cityId != null && cityId.isNotEmpty) queryParams['cityId'] = cityId;
      if (categoryId != null && categoryId.isNotEmpty) queryParams['categoryId'] = categoryId;
      if (keyword != null && keyword.isNotEmpty) queryParams['keyword'] = keyword;

      final uri = Uri.parse('$baseUrl/events').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final content = body['data']?['content'] as List<dynamic>?;

        if (content != null && content.isNotEmpty) {
          return content.map((item) => EventItem.fromJson(item as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {
      // Fallback seamlessly to seed/mock dataset if REST API is offline
    }
    return MockDataService.feedEvents;
  }

  Future<bool> createEvent(EventItem newEvent) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/organizer/events'),
        headers: _headers,
        body: json.encode({
          'title': newEvent.title,
          'description': newEvent.description,
          'cityName': newEvent.city,
          'location': newEvent.location,
          'price': newEvent.price,
          'isFree': newEvent.isFree,
          'format': newEvent.format,
          'categories': newEvent.categories,
          'tags': newEvent.tags,
        }),
      ).timeout(const Duration(seconds: 3));
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
