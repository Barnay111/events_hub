import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/event.dart';
import '../models/organization.dart';
import 'localization_service.dart';

class ApiService {
  static final ApiService instance = ApiService._internal();
  factory ApiService() => instance;
  ApiService._internal();

  /// Боевой сервер по умолчанию; для локальной разработки:
  /// flutter run --dart-define=SERVER_URL=http://localhost:8080
  static const String serverUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'https://tolqyn.lunarteam.kz',
  );
  static const String baseUrl = '$serverUrl/api/v1';

  static const String privacyPolicyUrl = '$serverUrl/legal/privacy.html';
  static const String termsUrl = '$serverUrl/legal/terms.html';

  /// Документы на языке интерфейса: privacy.html (ru), privacy-kk.html, privacy-en.html.
  static String legalUrl(String page, String language) {
    final suffix = switch (language.toLowerCase()) {
      'kk' => '-kk',
      'en' => '-en',
      _ => '',
    };
    return '$serverUrl/legal/$page$suffix.html';
  }

  /// Куда приходят жалобы на события (тот же адрес, что в политике конфиденциальности).
  static const String supportEmail = String.fromEnvironment('SUPPORT_EMAIL', defaultValue: 'tolqynsupport@gmail.com');

  /// Телефон и WhatsApp поддержки (те же, что на сайте и в документах).
  static const String supportPhone = '+77083974456';
  static const String supportPhoneDisplay = '+7 708 397 44 56';
  static const String whatsappUrl = 'https://wa.me/77083974456';

  /// Ссылка на чат WhatsApp с уже набранным сообщением.
  static Uri whatsappWithText(String text) =>
      Uri.parse('$whatsappUrl?text=${Uri.encodeComponent(text)}');

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept-Language': LocalizationService.instance.currentLanguage,
  };

  /// Предстоящие и идущие сейчас события для ленты, ближайшие первыми (до 100 штук).
  /// Бросает исключение при сетевой/HTTP-ошибке — экран показывает ошибку и «Повторить»,
  /// демо-данных в релизе нет.
  Future<List<EventItem>> fetchFeed() async {
    final uri = Uri.parse('$baseUrl/events').replace(
      queryParameters: {
        'activeFrom': DateTime.now().toUtc().toIso8601String(),
        'size': '100',
        'sort': 'startAt,asc',
      },
    );
    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('GET /events failed: ${response.statusCode}');
    }
    final data =
        json.decode(utf8.decode(response.bodyBytes))['data']
            as Map<String, dynamic>?;
    final content = data?['content'] as List<dynamic>? ?? const [];
    return content
        .map((item) => EventItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Events running at some point within [from, to) — including ones that started earlier
  /// and are still ongoing. Walks all pages (max 100 per page).
  /// Throws on network/HTTP errors.
  Future<List<EventItem>> fetchEventsInRange(DateTime from, DateTime to) async {
    final result = <EventItem>[];
    var page = 0;
    var totalPages = 1;

    while (page < totalPages) {
      final uri = Uri.parse('$baseUrl/events').replace(
        queryParameters: {
          'activeFrom': from.toUtc().toIso8601String(),
          'activeTo': to.toUtc().toIso8601String(),
          'page': '$page',
          'size': '100',
          'sort': 'startAt,asc',
        },
      );

      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('GET /events failed: ${response.statusCode}');
      }

      final data =
          json.decode(utf8.decode(response.bodyBytes))['data']
              as Map<String, dynamic>?;
      final content = data?['content'] as List<dynamic>? ?? const [];
      result.addAll(
        content.map((item) => EventItem.fromJson(item as Map<String, dynamic>)),
      );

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
    final data =
        json.decode(utf8.decode(response.bodyBytes))['data']
            as Map<String, dynamic>;
    return OrganizationProfile.fromJson(data);
  }

  /// Published events of the organization that have not ended yet, soonest first.
  Future<List<EventItem>> fetchOrganizationEvents(String organizationId) async {
    final uri = Uri.parse('$baseUrl/events').replace(
      queryParameters: {
        'organizationId': organizationId,
        'activeFrom': DateTime.now().toUtc().toIso8601String(),
        'size': '50',
        'sort': 'startAt,asc',
      },
    );
    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception(
        'GET /events?organizationId failed: ${response.statusCode}',
      );
    }
    final data =
        json.decode(utf8.decode(response.bodyBytes))['data']
            as Map<String, dynamic>?;
    final content = data?['content'] as List<dynamic>? ?? const [];
    return content
        .map((item) => EventItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
