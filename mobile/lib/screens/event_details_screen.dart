import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/event.dart';
import '../services/api_service.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import '../widgets/event_poster.dart';
import '../widgets/favorite_button.dart';
import '../widgets/language_selector.dart';
import '../widgets/performer_sheet.dart';
import 'organizer_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventItem event;
  final VoidCallback onBack;

  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.onBack,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  Future<void> _openRegistration(Uri? uri) async {
    if (uri == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(LocalizationService.instance.tr('link_open_error'))),
      );
    }
  }

  /// Жалоба на событие (App Store 1.2: пользовательский контент должен иметь способ пожаловаться).
  /// Открывает письмо модератору с id события и причиной.
  Future<void> _reportEvent() async {
    final loc = LocalizationService.instance;
    final reason = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.tr('report_title'),
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                loc.tr('report_subtitle'),
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              for (final key in ['report_fraud', 'report_false', 'report_offensive', 'report_other'])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.tr(key), style: TextStyle(color: AppColors.textPrimary)),
                  trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
                  onTap: () => Navigator.pop(sheetContext, loc.tr(key)),
                ),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !mounted) return;

    final event = widget.event;
    final details = 'Событие: ${event.title}\nID: ${event.id}\nОрганизатор: ${event.organizerName}\nПричина: $reason';
    final uri = Uri(
      scheme: 'mailto',
      path: ApiService.supportEmail,
      query: _encodeQuery({
        'subject': 'Tolqyn: жалоба на событие ${event.id}',
        'body': '$details\n\nКомментарий:\n',
      }),
    );
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(uri);
    } catch (_) {}
    if (!ok) {
      // нет почтового приложения — та же жалоба в WhatsApp
      try {
        ok = await launchUrl(
          ApiService.whatsappWithText('Tolqyn: жалоба на событие\n$details'),
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {}
    }
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${loc.tr('report_no_mail')}${ApiService.supportEmail}, WhatsApp ${ApiService.supportPhoneDisplay}'),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  /// mailto не любит «+» вместо пробелов, поэтому кодируем вручную.
  static String _encodeQuery(Map<String, String> params) => params.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
      .join('&');

  @override
  Widget build(BuildContext context) {
    final event = widget.event;

    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final loc = LocalizationService.instance;
        // Регистрация и покупка билетов — на сайте организатора; кнопка только ведёт туда.
        final registrationClosed = !event.isOpenRegistration;
        final registrationUri = event.registrationUri;
        final ctaDisabled = registrationClosed || registrationUri == null;

        // Calculate event category types for dynamic rendering
        final isConcert =
            event.categories.any((c) => c.contains('Концерт')) ||
            event.tags.any((t) => t.toLowerCase().contains('концерт')) ||
            event.title.toLowerCase().contains('концерт') ||
            event.title.toLowerCase().contains('нуртас');
        final isStandup =
            event.categories.any(
              (c) => c.contains('Юмор') || c.contains('Стендап'),
            ) ||
            event.tags.any(
              (t) =>
                  t.toLowerCase().contains('стендап') ||
                  t.toLowerCase().contains('юмор') ||
                  t.toLowerCase().contains('қабырға'),
            );
        final isSport =
            event.categories.any(
              (c) => c.contains('Спорт') || c.contains('Футбол'),
            ) ||
            event.tags.any(
              (t) =>
                  t.toLowerCase().contains('спорт') ||
                  t.toLowerCase().contains('кайсар') ||
                  t.toLowerCase().contains('кпл'),
            );
        final isGrant = event.categories.any(
          (c) => c.contains('Грант') || c.contains('Бизнес'),
        );
        final isHackathon =
            event.categories.any(
              (c) => c.contains('IT') || c.contains('Хакатон'),
            ) ||
            event.tags.any((t) => t.toLowerCase().contains('хакатон'));

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onBack,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            color: AppColors.textPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        loc.tr('event_details_title'),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const LanguageSelectorDropdown(compact: true),
                    ],
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hero Image Banner Card
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              EventPoster(
                                imageUrl: event.imageUrl,
                                height: 300,
                              ),
                              Container(
                                height: 300,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      AppColors.card.withValues(alpha: 0.95),
                                    ],
                                    stops: const [0.65, 1.0],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),

                              // Status Badge (Registration Open)
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.emerald.withValues(
                                      alpha: 0.9,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.circle,
                                        color: Colors.white,
                                        size: 8,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        loc.tr('status_reg_open'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Top Right Share & Bookmark Actions
                              Positioned(
                                top: 12,
                                right: 12,
                                child: Row(
                                  children: [
                                    Tooltip(
                                      message: loc.tr('report_event'),
                                      child: GestureDetector(
                                        onTap: _reportEvent,
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.6,
                                            ),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Semantics(
                                            label: loc.tr('report_event'),
                                            button: true,
                                            child: const Icon(
                                              Icons.flag_outlined,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FavoriteButton(event: event),
                                  ],
                                ),
                              ),

                              // Format & Price overlay
                              Positioned(
                                bottom: 12,
                                left: 12,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.chipBackground,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        event.price,
                                        style: TextStyle(
                                          color: AppColors.primaryLight,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.chipBackground,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            color: AppColors.textMuted,
                                            size: 12,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${event.format} · ${event.city}',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Main Title
                        Text(
                          event.title,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.25,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Hashtag Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: event.tags.map((tag) {
                              return Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Organizer Card — opens the organizer profile
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openOrganizer(event),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.hub_outlined,
                                    color: AppColors.primaryLight,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        event.organizerName,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (event.isOrganizerVerified) ...[
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: AppColors.emerald,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                loc.tr('organizer_verified'),
                                                style: TextStyle(
                                                  color: AppColors.emerald,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        loc.tr('organizer_profile'),
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward,
                                        color: AppColors.textPrimary,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (event.performers.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            (isConcert || isStandup)
                                ? loc.tr('performers_on_stage')
                                : loc.tr('performers_speakers'),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...event.performers.map(
                            (p) => _buildPerformerCard(p, loc),
                          ),
                        ],

                        const SizedBox(height: 20),

                        // Section Title: КЛЮЧЕВЫЕ УСЛОВИЯ
                        Text(
                          'КЛЮЧЕВЫЕ УСЛОВИЯ',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 2x2 Grid Conditions
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.35,
                          children: [
                            _buildConditionCard(
                              icon: Icons.calendar_month_outlined,
                              title: 'Даты проведения',
                              value: event.dates,
                              subtitle: isHackathon
                                  ? '2 дня хакатона'
                                  : (isConcert
                                        ? 'Шоу-программа'
                                        : (isStandup
                                              ? '90 минут сольника'
                                              : (isSport
                                                    ? '120 минут матча'
                                                    : 'Главный зал'))),
                            ),
                            _buildConditionCard(
                              icon: Icons.access_time,
                              title: (isConcert || isSport || isStandup)
                                  ? 'Время начала'
                                  : 'Дедлайн заявок',
                              value: (isConcert || isSport || isStandup)
                                  ? event.time
                                  : event.deadline,
                              subtitle: (isConcert || isSport || isStandup)
                                  ? 'Открытие дверей 18:30'
                                  : event.registrationCountdown,
                              subtitleColor: AppColors.emerald,
                            ),
                            _buildConditionCard(
                              icon: event.hasPrizes || isHackathon
                                  ? Icons.emoji_events_outlined
                                  : ((isConcert || isSport || isStandup)
                                        ? Icons.confirmation_number_outlined
                                        : Icons.monetization_on_outlined),
                              title: event.hasPrizes || isHackathon
                                  ? 'Призовой фонд'
                                  : ((isConcert || isSport || isStandup)
                                        ? 'Билеты'
                                        : 'Стоимость'),
                              value:
                                  event.hasPrizes && event.prizePool.isNotEmpty
                                  ? event.prizePool
                                  : ((isConcert || isSport || isStandup)
                                        ? event.price
                                        : (event.isFree
                                              ? 'Бесплатно'
                                              : event.price)),
                              subtitle:
                                  event.hasPrizes && event.prizePool.isNotEmpty
                                  ? 'Награды участникам'
                                  : ((isConcert || isSport || isStandup)
                                        ? 'Вход по билетам'
                                        : (event.isFree
                                              ? 'Свободный вход'
                                              : 'Регистрация')),
                            ),
                            _buildConditionCard(
                              icon: (isConcert || isSport || isStandup)
                                  ? Icons.qr_code_scanner
                                  : Icons.verified_user_outlined,
                              title: (isConcert || isSport || isStandup)
                                  ? 'Вход на событие'
                                  : 'Сертификаты',
                              value: isStandup
                                  ? 'По билетам (12+)'
                                  : ((isConcert || isSport)
                                        ? 'По билетам (0+)'
                                        : (event.hasCertificate
                                              ? 'Официальный'
                                              : 'Участие')),
                              subtitle: (isConcert || isSport || isStandup)
                                  ? 'Контроль на входе'
                                  : (event.hasCertificate
                                        ? 'Всем участникам'
                                        : 'Подтверждение'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Section Title: МЕСТО ПРОВЕДЕНИЯ
                        Text(
                          'МЕСТО ПРОВЕДЕНИЯ',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Styled Map Widget Preview
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Stack(
                            children: [
                              // Map background placeholder
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  'https://images.unsplash.com/photo-1524661135-423995f22d0b?q=80&w=800',
                                  width: double.infinity,
                                  height: 180,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.black.withValues(alpha: 0.35),
                                ),
                              ),
                              // Map Marker Chip
                              Center(
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface.withValues(
                                      alpha: 0.95,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.primaryLight,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.business_center_outlined,
                                        color: AppColors.primaryLight,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          event.location,
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              // Bottom Location Bar inside Map
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.card.withValues(
                                      alpha: 0.95,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              event.organizerName,
                                              style: TextStyle(
                                                color: AppColors.textPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              event.location,
                                              style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 11,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: AppColors.cardBorder,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              '2GIS',
                                              style: TextStyle(
                                                color: AppColors.textPrimary,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.open_in_new,
                                              color: AppColors.textPrimary,
                                              size: 12,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Section Title: ИНФОРМАЦИЯ И РЕГЛАМЕНТ
                        Text(
                          'ИНФОРМАЦИЯ И РЕГЛАМЕНТ',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),

                        _buildInfoCard(
                          icon: isStandup
                              ? Icons.sentiment_very_satisfied_outlined
                              : (isSport
                                    ? Icons.sports_soccer_outlined
                                    : Icons.lightbulb_outline),
                          title: isStandup
                              ? 'О СТЕНДАП-КОНЦЕРТЕ'
                              : (isSport
                                    ? 'О СПОРТИВНОМ МАТЧЕ'
                                    : (isConcert
                                          ? 'О КОНЦЕРТЕ'
                                          : (isGrant
                                                ? 'О ГРАНТОВОЙ ПРОГРАММЕ'
                                                : (isHackathon
                                                      ? 'О ХАКАТОНЕ'
                                                      : 'О МЕРОПРИЯТИИ')))),
                          content: event.description,
                        ),

                        const SizedBox(height: 10),

                        _buildInfoCard(
                          icon: (isConcert || isSport || isStandup)
                              ? Icons.rule_sharp
                              : Icons.groups_outlined,
                          title: isStandup
                              ? 'ПРАВИЛА И ПОСЕЩЕНИЕ'
                              : (isSport
                                    ? 'ПРАВИЛА И ПОСЕЩЕНИЕ АРЕНЫ'
                                    : (isConcert
                                          ? 'ПРАВИЛА И ПОСЕЩЕНИЕ'
                                          : (isGrant
                                                ? 'КРИТЕРИИ ОТБОРА'
                                                : (isHackathon
                                                      ? 'ТРЕБОВАНИЯ К УЧАСТНИКАМ'
                                                      : 'УСЛОВИЯ УЧАСТИЯ')))),
                          content: isStandup
                              ? 'Вход по электронным или распечатанным билетам. Возрастное ограничение: 12+. Запись и видеосъемка во время выступления ограничены.'
                              : (isSport
                                    ? 'Вход по электронным или распечатанным билетам. Возрастное ограничение: 0+. Детям до 5 лет вход бесплатный без предоставления отдельного места. Рекомендуется прийти за 45 минут до начала матча.'
                                    : (isConcert
                                          ? 'Вход по электронным или распечатанным билетам. Рекомендуется прийти за 30 минут до начала концерта. На территории комплекса работает гардероб.'
                                          : (isGrant
                                                ? 'Заявки принимаются от зарегистрированных ИП, ТОО и стартап-проектов Кызылординской области. Обязательно наличие презентации и финансовой модели.'
                                                : (isHackathon
                                                      ? 'Команды от 2 до 5 человек. Приглашаются студенты, frontend/backend разработчики, data-аналитики и молодые IT-специалисты в возрасте от 16 до 35 лет.'
                                                      : 'Мероприятие открыто для всех жителей и гостей города Кызылорда. Предварительная регистрация доступна в приложении.')))),
                        ),

                        const SizedBox(height: 10),

                        _buildInfoCard(
                          icon: isStandup
                              ? Icons.mic_external_on_outlined
                              : (isSport
                                    ? Icons.emoji_events_outlined
                                    : (isConcert
                                          ? Icons.music_note_outlined
                                          : Icons.work_outline)),
                          title: isStandup
                              ? 'АВТОРСКАЯ ПРОГРАММА «ҚАБЫРҒА»'
                              : (isSport
                                    ? 'ПРЕМЬЕР-ЛИГА КАЗАХСТАНА (КПЛ)'
                                    : (isConcert
                                          ? 'ПРОГРАММА ВЕЧЕРА'
                                          : (isGrant
                                                ? 'ПРОЦЕСС РАССМОТРЕНИЯ'
                                                : (isHackathon
                                                      ? 'ФОРМАТ ПРОВЕДЕНИЯ'
                                                      : 'ОРГАНИЗАЦИОННЫЕ ДЕТАЛИ')))),
                          content: isStandup
                              ? 'Сольный стендап-концерт Жансая Мұратбекқызы «Қабырға» — өмірлік қызықты оқиғалар, шынайы әзілдер мен ерекше комедиялық атмосфера.'
                              : (isSport
                                    ? 'Центральный матч тура между ФК «Кайсар» и ФК «Ордабасы» на домашней Кайсар Арене. Жарқын ойын мен шынайы эмоцияның куәсі болыңыз!'
                                    : (isConcert
                                          ? 'Живой звук, исполнение золотых хитов и новых композиций, световое представление, а также автограф-сессия с Кайратом Нуртасом после концерта.'
                                          : (isGrant
                                                ? '1 этап: Фильтрация заявок и проверка документов. 2 этап: Защита проектов перед экспертной комиссией. 3 этап: Подписание договоров гранта.'
                                                : (isHackathon
                                                      ? '48 часов непрерывного коддинга, менторские сессии с экспертами индустрии и финальный очный питчинг перед жюри инвесторов.'
                                                      : 'Все необходимые информационные материалы и инструкции будут отправлены участникам после подтверждения регистрации.')))),
                        ),

                        const SizedBox(height: 10),

                        // Source Link Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.link,
                                    color: AppColors.textMuted,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Источник: kyzylorda-hub.kz',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    'Перейти',
                                    style: TextStyle(
                                      color: AppColors.primaryLight,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.north_east,
                                    color: AppColors.primaryLight,
                                    size: 14,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // Fixed Bottom CTA Action Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.cardBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.price,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                color: event.isOpenRegistration ? AppColors.emerald : AppColors.textMuted,
                                size: 8,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                event.isOpenRegistration
                                    ? loc.tr('status_reg_open')
                                    : loc.tr('status_reg_closed'),
                                style: TextStyle(
                                  color: event.isOpenRegistration ? AppColors.emerald : AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: ctaDisabled ? null : () => _openRegistration(registrationUri),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: ctaDisabled ? null : AppColors.primaryGradient,
                              color: ctaDisabled ? AppColors.cardElevated : null,
                              borderRadius: BorderRadius.circular(14),
                              border: ctaDisabled
                                  ? Border.all(color: AppColors.cardBorder)
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    registrationClosed
                                        ? loc.tr('status_reg_closed')
                                        : registrationUri == null
                                            ? loc.tr('cta_no_link')
                                            : event.isFree
                                                ? loc.tr('cta_apply')
                                                : loc.tr('cta_buy_ticket'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: ctaDisabled ? AppColors.textMuted : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  registrationClosed
                                      ? Icons.lock_outline
                                      : registrationUri == null
                                          ? Icons.link_off
                                          : Icons.north_east,
                                  color: ctaDisabled ? AppColors.textMuted : Colors.white,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openOrganizer(EventItem event) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrganizerScreen(
          organizationId: event.organizationId,
          organizerName: event.organizerName,
        ),
      ),
    );
  }

  Widget _buildPerformerCard(Performer performer, LocalizationService loc) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showPerformerSheet(context, performer),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            PerformerAvatar(performer: performer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    performer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (performer.role != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      performer.role!,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              loc.tr('performer_more'),
              style: TextStyle(
                color: AppColors.primaryLight,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.primaryLight,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    Color? subtitleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primaryLight, size: 18),
          ),
          const Spacer(),
          Text(
            title,
            style: TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              color: (subtitleColor ?? AppColors.textMuted),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryLight, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
