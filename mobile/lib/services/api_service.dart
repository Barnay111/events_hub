import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';
import '../models/organization.dart';
import 'localization_service.dart';
import 'mock_data.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();
  factory ApiService() => instance;
  ApiService._internal();

  /// Адрес сервера задаётся при сборке:
  /// flutter build ipa --dart-define=SERVER_URL=https://api.example.kz
  static const String serverUrl = String.fromEnvironment('SERVER_URL', defaultValue: 'http://localhost:8080');
  static const String baseUrl = '$serverUrl/api/v1';

  static const String privacyPolicyUrl = '$serverUrl/legal/privacy.html';
  static const String termsUrl = '$serverUrl/legal/terms.html';
  static const String deleteAccountUrl = '$serverUrl/legal/delete-account.html';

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
        final body = json.decode(utf8.decode(response.bodyBytes));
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

  /// Events running at some point within [from, to) — including ones that started earlier
  /// and are still ongoing. Walks all pages (max 100 per page).
  /// Throws on network/HTTP errors — no mock fallback, since mock events carry no dates.
  Future<List<EventItem>> fetchEventsInRange(DateTime from, DateTime to) async {
    final result = <EventItem>[];
    var page = 0;
    var totalPages = 1;

    while (page < totalPages) {
      final uri = Uri.parse('$baseUrl/events').replace(queryParameters: {
        'activeFrom': from.toUtc().toIso8601String(),
        'activeTo': to.toUtc().toIso8601String(),
        'page': '$page',
        'size': '100',
        'sort': 'startAt,asc',
      });

      final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('GET /events failed: ${response.statusCode}');
      }

      final data = json.decode(utf8.decode(response.bodyBytes))['data'] as Map<String, dynamic>?;
      final content = data?['content'] as List<dynamic>? ?? const [];
      result.addAll(content.map((item) => EventItem.fromJson(item as Map<String, dynamic>)));

      totalPages = (data?['totalPages'] as num?)?.toInt() ?? 0;
      page++;
    }
    return result;
  }

  /// Public profile of a verified organization. Throws on network/HTTP errors (404 for unverified ones).
  Future<OrganizationProfile> fetchOrganization(String id) async {
    final response = await http
        .get(Uri.parse('$baseUrl/organizations/$id'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('GET /organizations/$id failed: ${response.statusCode}');
    }
    final data = json.decode(utf8.decode(response.bodyBytes))['data'] as Map<String, dynamic>;
    return OrganizationProfile.fromJson(data);
  }

  /// Published events of the organization that have not ended yet, soonest first.
  Future<List<EventItem>> fetchOrganizationEvents(String organizationId) async {
    final uri = Uri.parse('$baseUrl/events').replace(queryParameters: {
      'organizationId': organizationId,
      'activeFrom': DateTime.now().toUtc().toIso8601String(),
      'size': '50',
      'sort': 'startAt,asc',
    });
    final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('GET /events?organizationId failed: ${response.statusCode}');
    }
    final data = json.decode(utf8.decode(response.bodyBytes))['data'] as Map<String, dynamic>?;
    final content = data?['content'] as List<dynamic>? ?? const [];
    return content.map((item) => EventItem.fromJson(item as Map<String, dynamic>)).toList();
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
