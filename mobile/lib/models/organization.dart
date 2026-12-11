/// Public profile of a verified organization (GET /organizations/{id}).
class OrganizationProfile {
  final String id;
  final String name;
  final String? description;
  final String? contacts;
  final int publishedEventsCount;

  const OrganizationProfile({
    required this.id,
    required this.name,
    this.description,
    this.contacts,
    this.publishedEventsCount = 0,
  });

  factory OrganizationProfile.fromJson(Map<String, dynamic> json) {
    String? nonBlank(dynamic v) {
      final t = v?.toString().trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    return OrganizationProfile(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: nonBlank(json['description']),
      contacts: nonBlank(json['contacts']),
      publishedEventsCount: (json['publishedEventsCount'] as num?)?.toInt() ?? 0,
    );
  }
}
