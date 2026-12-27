import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/organization.dart';
import '../services/api_service.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import 'event_details_screen.dart';

/// Organizer profile opened from an event: what the organization does, its contacts and upcoming events.
/// [organizationId] is null for events without an organization (e.g. offline mock data) — then only the
/// name is shown.
class OrganizerScreen extends StatefulWidget {
  final String? organizationId;
  final String organizerName;

  const OrganizerScreen({super.key, required this.organizationId, required this.organizerName});

  @override
  State<OrganizerScreen> createState() => _OrganizerScreenState();
}

class _OrganizerScreenState extends State<OrganizerScreen> {
  OrganizationProfile? _profile;
  List<EventItem> _events = [];
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.organizationId;
    if (id == null) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await Future.wait([
        ApiService.instance.fetchOrganization(id),
        ApiService.instance.fetchOrganizationEvents(id),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as OrganizationProfile;
        _events = results[1] as List<EventItem>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _openEvent(EventItem event) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (routeContext) => EventDetailsScreen(
        event: event,
        onBack: () => Navigator.of(routeContext).pop(),
      ),
    ));
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final loc = LocalizationService.instance;
        final name = _profile?.name ?? widget.organizerName;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        loc.tr('organizer_profile'),
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primaryLight,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      children: [
                        _buildHeader(name, loc),
                        const SizedBox(height: 20),
                        if (_loading)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(child: CircularProgressIndicator(color: AppColors.primaryLight)),
                          )
                        else if (_failed)
                          _buildError(loc)
                        else ...[
                          _sectionTitle(loc.tr('organizer_about')),
                          _card(Text(
                            _profile?.description ?? loc.tr('organizer_no_description'),
                            style: TextStyle(
                              color: _profile?.description != null ? AppColors.textPrimary : AppColors.textMuted,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          )),
                          if (_profile?.contacts != null) ...[
                            const SizedBox(height: 20),
                            _sectionTitle(loc.tr('organizer_contacts')),
                            _card(Row(
                              children: [
                                Icon(Icons.contact_mail_outlined, color: AppColors.primaryLight, size: 18),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SelectableText(
                                    _profile!.contacts!,
                                    style: TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.4),
                                  ),
                                ),
                              ],
                            )),
                          ],
                          if (widget.organizationId != null) ...[
                            const SizedBox(height: 20),
                            _sectionTitle(loc.tr('organizer_upcoming')),
                            if (_events.isEmpty)
                              _card(Text(loc.tr('organizer_no_upcoming'),
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 14)))
                            else
                              ..._events.map(_buildEventRow),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String name, LocalizationService loc) {
    final verified = _profile != null;
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            _initials(name),
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          name,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        if (verified) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: AppColors.emerald, size: 14),
              const SizedBox(width: 4),
              Text(
                loc.tr('organizer_verified'),
                style: TextStyle(color: AppColors.emerald, fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${loc.tr('organizer_published_count')}: ${_profile!.publishedEventsCount}',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildError(LocalizationService loc) {
    return Column(
      children: [
        Icon(Icons.cloud_off, color: AppColors.textMuted, size: 36),
        const SizedBox(height: 10),
        Text(loc.tr('organizer_load_error'),
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _load,
          child: Text(loc.tr('retry'), style: TextStyle(color: AppColors.primaryLight)),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      );

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: child,
      );

  String _when(EventItem event) {
    final start = event.startAt;
    if (start == null) return '${event.dates} · ${event.time}';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(start.day)}.${two(start.month)}.${start.year} · ${two(start.hour)}:${two(start.minute)}';
  }

  Widget _buildEventRow(EventItem event) {
    return GestureDetector(
      onTap: () => _openEvent(event),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: event.imageUrl.trim().isEmpty
                  ? Container(
                      width: 64,
                      height: 64,
                      color: AppColors.surface,
                      child: Icon(Icons.event_outlined, color: AppColors.textMuted),
                    )
                  : Image.network(
                      event.imageUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(width: 64, height: 64, color: AppColors.surface),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(_when(event), style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    event.price,
                    style: TextStyle(color: AppColors.emerald, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
