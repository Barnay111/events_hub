class EventItem {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String organizerName;
  final String organizerRole;
  final bool isOrganizerVerified;
  final String city;
  final String location;
  final String format; // 'Офлайн', 'Онлайн', 'Гибрид'
  final String dates;
  final String time;
  final String deadline;
  final String daysLeft;
  final String price; // 'Бесплатно' or '3 500 000 ₸'
  final String prizePool;
  final String certificate;
  final bool isFree;
  final bool hasCertificate;
  final bool hasPrizes;
  final bool isOpenRegistration;
  final int viewsCount;
  final int registrationsCount;
  final int spotsRemaining;
  final List<String> categories;
  final List<String> tags;
  final String publicationStatus; // 'PUBLISHED', 'PENDING_REVIEW', 'DRAFT'
  bool isFavorite;

  EventItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.organizerName,
    this.organizerRole = 'Организатор',
    this.isOrganizerVerified = true,
    required this.city,
    required this.location,
    required this.format,
    required this.dates,
    required this.time,
    required this.deadline,
    required this.daysLeft,
    required this.price,
    this.prizePool = '',
    this.certificate = 'Официальный',
    this.isFree = true,
    this.hasCertificate = true,
    this.hasPrizes = false,
    this.isOpenRegistration = true,
    this.viewsCount = 142,
    this.registrationsCount = 38,
    this.spotsRemaining = 18,
    required this.categories,
    required this.tags,
    this.publicationStatus = 'PUBLISHED',
    this.isFavorite = false,
  });

  factory EventItem.fromJson(Map<String, dynamic> json) {
    String cityName = 'Кызылорда';
    if (json['city'] is Map) {
      cityName = json['city']['name'] ?? 'Кызылорда';
    } else if (json['cityName'] != null) {
      cityName = json['cityName'].toString();
    }

    String formatStr = 'Офлайн';
    if (json['eventFormat'] == 'ONLINE' || json['format'] == 'Онлайн') {
      formatStr = 'Онлайн';
    } else if (json['eventFormat'] == 'HYBRID' || json['format'] == 'Гибрид') {
      formatStr = 'Гибрид';
    }

    return EventItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? 'https://images.unsplash.com/photo-1531482615713-2afd69097998?q=80&w=1200',
      organizerName: json['organizationName'] ?? json['organizerName'] ?? 'Kyzylorda Hub & IT Park',
      isOrganizerVerified: json['isOrganizerVerified'] ?? true,
      city: cityName,
      location: json['location'] ?? 'IT Park Kyzylorda, ул. Айтеке би, 28',
      format: formatStr,
      dates: json['dates'] ?? 'Октябрь 2026',
      time: json['time'] ?? '19:00',
      deadline: json['registrationDeadline']?.toString() ?? 'До дедлайна',
      daysLeft: json['daysLeft'] ?? 'Регистрация открыта',
      price: (json['isFree'] == true || json['price'] == 0 || json['price'] == 0.0) ? 'Бесплатно' : '${json['price']} ₸',
      prizePool: json['prizePool'] ?? '',
      isFree: json['isFree'] ?? (json['price'] == 0 || json['price'] == 0.0),
      hasCertificate: json['hasCertificate'] ?? false,
      hasPrizes: json['hasPrizes'] ?? false,
      isOpenRegistration: json['isOpenRegistration'] ?? true,
      categories: (json['categories'] as List?)?.map((e) => e is Map ? (e['name']?.toString() ?? '') : e.toString()).where((e) => e.isNotEmpty).toList() ?? ['Культура'],
      tags: (json['tags'] as List?)?.map((e) => e is Map ? (e['name']?.toString() ?? '') : e.toString()).where((e) => e.isNotEmpty).toList() ?? ['#Кызылорда'],
      publicationStatus: json['publicationStatus'] ?? 'PUBLISHED',
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}
