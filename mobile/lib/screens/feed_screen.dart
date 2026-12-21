import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/localization_service.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/city_selector.dart';
import '../widgets/language_selector.dart';

class FeedScreen extends StatefulWidget {
  final Function(EventItem) onEventSelected;

  const FeedScreen({super.key, required this.onEventSelected});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  String selectedCategory = 'Все';
  bool onlyFree = false;
  bool openRegistration = false;
  bool withPrizes = false;
  String searchQuery = '';

  List<EventItem> _events = [];
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final events = await ApiService.instance.fetchFeed();
      if (!mounted) return;
      setState(() {
        _events = events;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  /// Ближайшее событие — для блока анонса, только без фильтров и поиска.
  EventItem? get _featured {
    final noFilters =
        selectedCategory == 'Все' &&
        searchQuery.trim().isEmpty &&
        !onlyFree &&
        !openRegistration &&
        !withPrizes;
    if (!noFilters) return null;
    final list = filteredEvents;
    return list.isEmpty ? null : list.first;
  }

  final List<String> categories = [
    'Все',
    'IT & Хакатоны',
    'Концерты',
    'Юмор & Стендап',
    'Гранты & Бизнес',
    'Образование',
    'Спорт',
    'Культура',
  ];

  List<EventItem> get filteredEvents {
    final upcoming = _events.where((event) => !event.hasEnded).toList()
      ..sort((a, b) {
        if (a.startAt == null) return 1;
        if (b.startAt == null) return -1;
        return a.startAt!.compareTo(b.startAt!);
      });
    return upcoming.where((event) {
      // 1. Search Query Filter
      if (searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        final inTitle = event.title.toLowerCase().contains(q);
        final inDesc = event.description.toLowerCase().contains(q);
        final inLoc = event.location.toLowerCase().contains(q);
        final inTags = event.tags.any((t) => t.toLowerCase().contains(q));
        if (!inTitle && !inDesc && !inLoc && !inTags) return false;
      }

      // 2. Category Pill Filter
      if (selectedCategory != 'Все') {
        final matchesCategory =
            event.categories.any((cat) {
              final catLower = cat.toLowerCase();
              if (selectedCategory == 'IT & Хакатоны' &&
                  (catLower == 'it' ||
                      catLower == 'хакатон' ||
                      catLower == 'smartcity')) {
                return true;
              }
              if (selectedCategory == 'Концерты' &&
                  (catLower == 'концерты' ||
                      catLower == 'концерт' ||
                      catLower == 'музыка')) {
                return true;
              }
              if (selectedCategory == 'Юмор & Стендап' &&
                  (catLower == 'юмор' ||
                      catLower == 'стендап' ||
                      catLower == 'комедия')) {
                return true;
              }
              if (selectedCategory == 'Гранты & Бизнес' &&
                  (catLower == 'гранты' ||
                      catLower == 'бизнес' ||
                      catLower == 'стартап')) {
                return true;
              }
              if (selectedCategory == 'Образование' &&
                  (catLower == 'образование' || catLower == 'сертификат')) {
                return true;
              }
              if (selectedCategory == 'Спорт' &&
                  (catLower == 'спорт' ||
                      catLower == 'турнир' ||
                      catLower == 'марафон')) {
                return true;
              }
              if (selectedCategory == 'Культура' &&
                  (catLower == 'культура' ||
                      catLower == 'театр' ||
                      catLower == 'музыка')) {
                return true;
              }
              return catLower == selectedCategory.toLowerCase();
            }) ||
            event.tags.any((tag) {
              final tagLower = tag.toLowerCase();
              if (selectedCategory == 'IT & Хакатоны' &&
                  (tagLower.contains('it') ||
                      tagLower.contains('хакатон') ||
                      tagLower.contains('smartcity'))) {
                return true;
              }
              if (selectedCategory == 'Концерты' &&
                  (tagLower.contains('концерт') ||
                      tagLower.contains('музык') ||
                      tagLower.contains('шоу'))) {
                return true;
              }
              if (selectedCategory == 'Юмор & Стендап' &&
                  (tagLower.contains('юмор') ||
                      tagLower.contains('стендап') ||
                      tagLower.contains('комед') ||
                      tagLower.contains('қабырға'))) {
                return true;
              }
              if (selectedCategory == 'Гранты & Бизнес' &&
                  (tagLower.contains('грант') ||
                      tagLower.contains('бизнес') ||
                      tagLower.contains('стартап'))) {
                return true;
              }
              if (selectedCategory == 'Образование' &&
                  (tagLower.contains('образовани') ||
                      tagLower.contains('сертификат') ||
                      tagLower.contains('воркшоп'))) {
                return true;
              }
              if (selectedCategory == 'Спорт' &&
                  (tagLower.contains('спорт') ||
                      tagLower.contains('марафон') ||
                      tagLower.contains('турнир'))) {
                return true;
              }
              if (selectedCategory == 'Культура' &&
                  (tagLower.contains('культура') ||
                      tagLower.contains('театр') ||
                      tagLower.contains('музык') ||
                      tagLower.contains('концерт'))) {
                return true;
              }
              return false;
            });
        if (!matchesCategory) return false;
      }

      // 3. Quick Filter Options
      if (onlyFree && !event.isFree) return false;
      if (openRegistration && !event.isOpenRegistration) return false;
      if (withPrizes && !event.hasPrizes) return false;

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext meContext) {
    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final loc = LocalizationService.instance;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadEvents,
              color: AppColors.primaryLight,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // Top App Bar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          // Logo Icon
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.asset(
                                'assets/images/jiyn_logo.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOLQYN',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const CitySelectorDropdown(),
                            ],
                          ),
                          const Spacer(),
                          // Language Dropdown Selector
                          const LanguageSelectorDropdown(compact: true),
                        ],
                      ),
                    ),
                  ),

                  // Search Bar & Filter Button
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: AppColors.textMuted,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Поиск событий, хакатонов, грантов...',
                                        hintStyle: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 13,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                      onChanged: (val) {
                                        setState(() => searchQuery = val);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Horizontal Category Pills
                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: categories.map((cat) {
                          final isSelected = selectedCategory == cat;
                          return GestureDetector(
                            onTap: () => setState(() => selectedCategory = cat),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.card,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryLight
                                      : AppColors.cardBorder,
                                ),
                              ),
                              child: Text(
                                cat == 'Все'
                                    ? loc.tr('cat_all')
                                    : (cat == 'IT & Хакатоны'
                                          ? loc.tr('cat_it')
                                          : (cat == 'Концерты'
                                                ? loc.tr('cat_concerts')
                                                : (cat == 'Образование'
                                                      ? loc.tr('cat_edu')
                                                      : (cat == 'Спорт'
                                                            ? loc.tr(
                                                                'cat_sport',
                                                              )
                                                            : (cat == 'Культура'
                                                                  ? loc.tr(
                                                                      'cat_culture',
                                                                    )
                                                                  : (cat == 'Гранты & Бизнес'
                                                                        ? loc.tr(
                                                                            'cat_grants',
                                                                          )
                                                                        : cat)))))),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // Quick Filter Toggle Badges
                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          _buildQuickFilterChip(
                            label: 'Только бесплатные',
                            icon: Icons.circle,
                            iconColor: AppColors.emerald,
                            isActive: onlyFree,
                            onTap: () => setState(() => onlyFree = !onlyFree),
                          ),
                          _buildQuickFilterChip(
                            label: 'Открыт прием заявок',
                            icon: Icons.access_time_filled,
                            iconColor: AppColors.primaryLight,
                            isActive: openRegistration,
                            onTap: () => setState(
                              () => openRegistration = !openRegistration,
                            ),
                          ),
                          _buildQuickFilterChip(
                            label: 'С призами',
                            icon: Icons.emoji_events,
                            iconColor: Colors.amber,
                            isActive: withPrizes,
                            onTap: () =>
                                setState(() => withPrizes = !withPrizes),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_featured != null) ...[
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: AppColors.primaryLight,
                              size: 8,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'БЛИЖАЙШЕЕ СОБЫТИЕ',
                              style: TextStyle(
                                color: AppColors.primaryLight,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buildFeaturedCard(_featured!)),
                  ],

                  const SliverToBoxAdapter(child: SizedBox(height: 12)),

                  // Section Header: СОБЫТИЯ И ДЕДЛАЙНЫ
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'СОБЫТИЯ И ДЕДЛАЙНЫ',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                          ),
                          Text(
                            'Смотреть все (${filteredEvents.length})',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Event Cards List, Loading, Error or Empty State
                  _loading
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryLight,
                              ),
                            ),
                          ),
                        )
                      : _hasError
                      ? SliverToBoxAdapter(child: _buildErrorState(loc))
                      : filteredEvents.isEmpty
                      ? SliverToBoxAdapter(
                          child: Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.filter_alt_off_outlined,
                                  color: AppColors.textMuted,
                                  size: 44,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Мероприятия не найдены',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'По выбранным фильтрам нет актуальных событий. Попробуйте сбросить фильтры.',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedCategory = 'Все';
                                      searchQuery = '';
                                      onlyFree = false;
                                      openRegistration = false;
                                      withPrizes = false;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'Сбросить фильтры',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final event = filteredEvents[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              child: GestureDetector(
                                onTap: () => widget.onEventSelected(event),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.cardBorder,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Category Tags & Bookmark
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: event.categories.map((
                                              cat,
                                            ) {
                                              final isCert =
                                                  cat == 'Сертификат';
                                              final isIT =
                                                  cat == 'IT' ||
                                                  cat == 'Хакатон';
                                              return Container(
                                                margin: const EdgeInsets.only(
                                                  right: 6,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isIT
                                                      ? AppColors.primary
                                                      : (isCert
                                                            ? AppColors.emerald
                                                                  .withValues(
                                                                    alpha: 0.2,
                                                                  )
                                                            : AppColors
                                                                  .chipBackground),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  cat,
                                                  style: TextStyle(
                                                    color: isCert
                                                        ? AppColors.emerald
                                                        : (isIT
                                                              ? Colors.white
                                                              : AppColors
                                                                    .textPrimary),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                          FavoriteButton(
                                            event: event,
                                            size: 32,
                                            radius: 8,
                                            background:
                                                AppColors.chipBackground,
                                            inactiveColor:
                                                AppColors.textSecondary,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      // Event Title
                                      Text(
                                        event.title,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        event.organizerName,
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Details Row (Format & Date)
                                      Row(
                                        children: [
                                          Icon(
                                            event.format == 'Онлайн'
                                                ? Icons.videocam_outlined
                                                : Icons.apartment_outlined,
                                            color: AppColors.textMuted,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              event.location,
                                              style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.calendar_today_outlined,
                                            color: AppColors.textMuted,
                                            size: 14,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            event.dates,
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),
                                      Divider(
                                        color: AppColors.cardBorder,
                                        height: 1,
                                      ),
                                      const SizedBox(height: 10),

                                      // Bottom Status & Link
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.circle,
                                                  color: AppColors.emerald,
                                                  size: 8,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    '${event.daysLeft} · ${event.price}',
                                                    style: TextStyle(
                                                      color: AppColors.emerald,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Row(
                                            children: [
                                              Text(
                                                'Детали',
                                                style: TextStyle(
                                                  color: AppColors.primaryLight,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Icon(
                                                Icons.chevron_right,
                                                color: AppColors.primaryLight,
                                                size: 16,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }, childCount: filteredEvents.length),
                        ),

                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(LocalizationService loc) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, color: AppColors.textMuted, size: 44),
          const SizedBox(height: 12),
          Text(
            loc.tr('calendar_load_error'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _loadEvents,
            icon: Icon(Icons.refresh, color: AppColors.primaryLight),
            label: Text(
              loc.tr('retry'),
              style: TextStyle(color: AppColors.primaryLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCard(EventItem event) {
    final badges = <Widget>[
      if (event.categories.isNotEmpty)
        _badge(event.categories.first, AppColors.primary, bold: true),
      if (event.hasPrizes && event.prizePool.isNotEmpty)
        _badge(event.prizePool, AppColors.emerald, bold: true),
      _badge(event.price, Colors.black.withValues(alpha: 0.6)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () => widget.onEventSelected(event),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Image.network(
                    event.imageUrl,
                    height: 190,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Container(height: 190, color: AppColors.surface),
                  ),
                  Container(
                    height: 190,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.card.withValues(alpha: 0.95),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 56,
                    child: Wrap(spacing: 6, runSpacing: 6, children: badges),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FavoriteButton(event: event, iconSize: 20),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: AppColors.emerald,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.registrationCountdown,
                            style: TextStyle(
                              color: AppColors.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          event.dates,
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
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.organizerName.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primaryLight,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${event.format} · ${event.location}',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Подробнее',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 16,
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
      ),
    );
  }

  Widget _badge(String text, Color color, {bool bold = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildQuickFilterChip({
    required String label,
    required IconData icon,
    required Color iconColor,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.primaryLight : AppColors.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 10),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
