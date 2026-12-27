import '../services/clock_service.dart';
import '../services/event_date_format.dart';
import '../services/localization_service.dart';

/// Someone appearing at an event: the singer at a concert, a comedian, a speaker.
class Performer {
  final String name;
  final String? role;
  final String? description;
  final String? imageUrl;

  const Performer({required this.name, this.role, this.description, this.imageUrl});

  factory Performer.fromJson(Map<String, dynamic> json) => Performer(
        name: json['name']?.toString() ?? '',
        role: _nonBlank(json['role']),
        description: _nonBlank(json['description']),
        imageUrl: _nonBlank(json['imageUrl']),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'description': description,
        'imageUrl': imageUrl,
      };

  static String? _nonBlank(dynamic value) {
    final text = value?.toString().trim();
    return (text == null || text.isEmpty) ? null : text;
  }
}

class EventItem {
  final String id;
  final String title;
  final String description;
  /// Постер или обложка; пустая строка — картинки нет.
  final String imageUrl;
  /// Название организации; пустая строка — организация не указана, строку организатора не показываем.
  final String organizerName;
  final String? organizationId; // null for events without an organization (and mock data)
  final String organizerRole;
  final bool isOrganizerVerified;
  final String city;
  /// Server city code (e.g. 'kyzylorda'); empty for old saved events.
  final String cityCode;
  final String location;
  final String format; // 'Офлайн', 'Онлайн', 'Гибрид'
  // Текстовые подписи — только запасной вариант для событий без startAt.
  // Если даты известны, подписи считаются от текущего времени (см. геттеры ниже).
  final String _dates;
  final String _time;
  final String _deadline;
  final String _daysLeft;
  final String price; // 'Бесплатно' or '3 500 000 ₸'
  final String prizePool;
  final String certificate;
  final bool isFree;
  final bool hasCertificate;
  final bool hasPrizes;
  final bool _isOpenRegistration;
  final int viewsCount;
  final int registrationsCount;
  final List<String> categories;
  /// Коды категорий с сервера (`cinema`, `concerts`…) — по ним работает фильтр ленты.
  final List<String> categoryCodes;
  final List<String> tags;
  final String publicationStatus; // 'PUBLISHED', 'PENDING_REVIEW', 'DRAFT'
  final DateTime? startAt; // local time; null for mock/seed events
  final DateTime? endAt;
  final DateTime? registrationDeadline;
  final List<Performer> performers;
  /// Сайт организатора, где подают заявку или покупают билеты. В приложении регистрации нет.
  final String? sourceUrl;

  EventItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.organizerName,
    this.organizationId,
    this.organizerRole = 'Организатор',
    this.isOrganizerVerified = true,
    required this.city,
    this.cityCode = '',
    required this.location,
    required this.format,
    this._dates = '',
    this._time = '',
    this._deadline = '',
    this._daysLeft = '',
    required this.price,
    this.prizePool = '',
    this.certificate = 'Официальный',
    this.isFree = true,
    this.hasCertificate = true,
    this.hasPrizes = false,
    this._isOpenRegistration = true,
    this.viewsCount = 142,
    this.registrationsCount = 38,
    required this.categories,
    this.categoryCodes = const [],
    required this.tags,
    this.publicationStatus = 'PUBLISHED',
    this.startAt,
    this.endAt,
    this.registrationDeadline,
    this.performers = const [],
    this.sourceUrl,
  });

  DateTime get _now => ClockService.instance.now;

  /// Названия категорий на языке приложения (для событий с сервера — по кодам).
  List<String> get categoryLabels {
    if (categoryCodes.length != categories.length) return categories;
    final loc = LocalizationService.instance;
    return [
      for (var i = 0; i < categories.length; i++) loc.categoryLabel(categoryCodes[i], fallback: categories[i]),
    ];
  }

  /// «18 – 19 декабря 2026»
  String get dates => startAt != null ? EventDateFormat.dateRange(startAt!, endAt) : _dates;

  /// «10:00» или «10:00 – 20:00»
  String get time => startAt != null ? EventDateFormat.timeRange(startAt!, endAt) : _time;

  /// «15 декабря, 23:59» / «Регистрация закрыта»; без дедлайна — время начала.
  String get deadline {
    if (registrationDeadline != null) return EventDateFormat.deadline(registrationDeadline!, _now);
    if (startAt != null) return '${EventDateFormat.dayMonth(startAt!)}, ${EventDateFormat.time(startAt!)}';
    return _deadline;
  }

  /// Обратный отсчёт до начала: «Через 3 дня», «Сегодня в 19:00», «Идёт сейчас», «Завершилось».
  String get daysLeft => startAt != null ? EventDateFormat.countdown(startAt!, endAt, _now) : _daysLeft;

  /// Сколько осталось на регистрацию (если есть дедлайн), иначе обратный отсчёт до начала.
  String get registrationCountdown {
    if (registrationDeadline != null && !hasEnded) {
      return EventDateFormat.untilDeadline(registrationDeadline!, _now);
    }
    return daysLeft;
  }

  bool get hasEnded => startAt != null && EventDateFormat.hasEnded(startAt!, endAt, _now);

  /// [sourceUrl] как ссылка http(s); без схемы считаем https. null, если ссылки нет или она битая.
  Uri? get registrationUri {
    final raw = sourceUrl?.trim();
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw.contains('://') ? raw : 'https://$raw');
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return null;
    return uri;
  }

  bool get isOpenRegistration =>
      _isOpenRegistration && !hasEnded && (registrationDeadline == null || registrationDeadline!.isAfter(_now));

  /// 700.0 → «700 ₸», 1400 → «1 400 ₸» (тонкий неразрывный пробел между разрядами).
  static String formatPrice(dynamic value) {
    final number = value is num ? value : num.tryParse(value?.toString() ?? '');
    if (number == null) return '${value ?? ''} ₸'.trim();
    final whole = number.round() == number ? number.round().toString() : number.toStringAsFixed(2);
    final parts = whole.split('.');
    final digits = parts.first.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '\u202f');
    return '${parts.length > 1 ? '$digits,${parts[1]}' : digits} ₸';
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }


  factory EventItem.fromJson(Map<String, dynamic> json) {
    String cityName = 'Кызылорда';
    var cityCode = (json['cityCode'] ?? '').toString();
    if (json['city'] is Map) {
      cityName = json['city']['name'] ?? 'Кызылорда';
      cityCode = (json['city']['code'] ?? cityCode).toString();
    } else if (json['cityName'] != null) {
      cityName = json['cityName'].toString();
    }

    // Backend sends the enum in `format` (OFFLINE/ONLINE/HYBRID); locally created
    // events may carry the display label instead.
    final rawFormat = (json['format'] ?? json['eventFormat'])?.toString();
    String formatStr = 'Офлайн';
    if (rawFormat == 'ONLINE' || rawFormat == 'Онлайн') {
      formatStr = 'Онлайн';
    } else if (rawFormat == 'HYBRID' || rawFormat == 'Гибрид') {
      formatStr = 'Гибрид';
    }

    // summary DTO: organizationId/organizationName; full DTO: nested organization
    final organization = json['organization'] is Map ? json['organization'] as Map : null;
    final organizationId = (json['organizationId'] ?? organization?['id'])?.toString();
    final organizerName = (json['organizationName'] ?? organization?['name'] ?? json['organizerName'])?.toString();

    final startAt = _parseDate(json['startAt']);
    final endAt = _parseDate(json['endAt']);

    return EventItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      // без организации — пусто: не подставляем чужое имя
      organizerName: organizerName ?? '',
      organizationId: organizationId,
      // only organizations that passed moderation can publish, so having one means it is verified
      isOrganizerVerified: json['isOrganizerVerified'] ?? organizationId != null,
      city: cityName,
      cityCode: cityCode,
      location: json['location'] ?? 'IT Park Kyzylorda, ул. Айтеке би, 28',
      format: formatStr,
      dates: json['dates']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      deadline: json['deadline']?.toString() ?? '',
      daysLeft: json['daysLeft']?.toString() ?? '',
      // priceLabel — готовая подпись из локального снимка (избранное)
      price: json['priceLabel']?.toString() ??
          ((json['isFree'] == true || json['price'] == 0 || json['price'] == 0.0) ? 'Бесплатно' : formatPrice(json['price'])),
      prizePool: json['prizePool'] ?? '',
      isFree: json['isFree'] ?? (json['price'] == 0 || json['price'] == 0.0),
      hasCertificate: json['hasCertificate'] ?? false,
      hasPrizes: json['hasPrizes'] ?? false,
      isOpenRegistration: json['isOpenRegistration'] ?? true,
      categories: (json['categories'] as List?)?.map((e) => e is Map ? (e['name']?.toString() ?? '') : e.toString()).where((e) => e.isNotEmpty).toList() ?? ['Культура'],
      categoryCodes: (json['categoryCodes'] as List?)?.map((e) => e.toString()).toList() ??
          (json['categories'] as List?)?.whereType<Map>().map((e) => e['code']?.toString() ?? '').where((e) => e.isNotEmpty).toList() ??
          const [],
      tags: (json['tags'] as List?)?.map((e) => e is Map ? (e['name']?.toString() ?? '') : e.toString()).where((e) => e.isNotEmpty).toList() ?? ['#Кызылорда'],
      publicationStatus: json['publicationStatus'] ?? 'PUBLISHED',
      startAt: startAt,
      endAt: endAt,
      registrationDeadline: _parseDate(json['registrationDeadline']),
      performers: (json['performers'] as List?)
              ?.whereType<Map>()
              .map((p) => Performer.fromJson(Map<String, dynamic>.from(p)))
              .where((p) => p.name.isNotEmpty)
              .toList() ??
          const [],
      sourceUrl: json['sourceUrl']?.toString(),
    );
  }

  /// Снимок для локального хранения; читается обратно через [EventItem.fromJson].
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'organizerName': organizerName,
        'organizationId': organizationId,
        'isOrganizerVerified': isOrganizerVerified,
        'cityName': city,
        'cityCode': cityCode,
        'location': location,
        'format': format,
        'dates': _dates,
        'time': _time,
        'deadline': _deadline,
        'daysLeft': _daysLeft,
        'priceLabel': price,
        'isFree': isFree,
        'prizePool': prizePool,
        'hasCertificate': hasCertificate,
        'hasPrizes': hasPrizes,
        'isOpenRegistration': _isOpenRegistration,
        'categories': categories,
        'categoryCodes': categoryCodes,
        'tags': tags,
        'publicationStatus': publicationStatus,
        'startAt': startAt?.toUtc().toIso8601String(),
        'endAt': endAt?.toUtc().toIso8601String(),
        'registrationDeadline': registrationDeadline?.toUtc().toIso8601String(),
        'performers': performers.map((p) => p.toJson()).toList(),
        'sourceUrl': sourceUrl,
      };
}
