import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/city_service.dart';
import '../services/localization_service.dart';
import '../services/api_service.dart';
import '../services/clock_service.dart';
import '../theme/app_theme.dart';
import '../widgets/language_selector.dart';

class CalendarScreen extends StatefulWidget {
  final Function(EventItem) onEventSelected;

  const CalendarScreen({super.key, required this.onEventSelected});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const int _daysAhead = 30;

  late DateTime today;
  late List<DateTime> days;
  late DateTime selectedDate;

  Map<DateTime, List<EventItem>> _eventsByDay = {};
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _resetDays();
    selectedDate = today;
    ClockService.instance.addListener(_onClockTick);
    CityService.instance.addListener(_onCityChanged);
    _loadEvents();
  }

  @override
  void dispose() {
    ClockService.instance.removeListener(_onClockTick);
    CityService.instance.removeListener(_onCityChanged);
    super.dispose();
  }

  /// Город, для которого загружены события: сервер отдаёт события одного города.
  String _loadedCity = CityService.instance.selectedCity.id;

  void _onCityChanged() {
    final city = CityService.instance.selectedCity.id;
    if (city == _loadedCity) return;
    _loadedCity = city;
    _loadEvents();
  }

  void _resetDays() {
    today = ClockService.instance.today;
    days = List.generate(
      _daysAhead,
      (index) => DateUtils.addDaysToDate(today, index),
    );
  }

  /// Наступили новые сутки — сдвигаем ленту дат и перезагружаем события.
  void _onClockTick() {
    if (ClockService.instance.today == today) return;
    setState(() {
      _resetDays();
      if (selectedDate.isBefore(today)) selectedDate = today;
    });
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      final rangeEnd = DateUtils.addDaysToDate(today, _daysAhead);
      final events = await ApiService.instance.fetchEventsInRange(
        today,
        rangeEnd,
      );
      if (!mounted) return;
      setState(() {
        _eventsByDay = _groupByDay(events, rangeEnd);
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

  /// Places each event on every local day from its start to its end (multi-day events
  /// such as hackathons show up on each day), clipped to the visible range
  /// (ongoing events that started before today appear from today on).
  Map<DateTime, List<EventItem>> _groupByDay(
    List<EventItem> events,
    DateTime rangeEnd,
  ) {
    final map = <DateTime, List<EventItem>>{};
    for (final event in events) {
      final start = event.startAt;
      if (start == null) continue;
      var firstDay = DateUtils.dateOnly(start);
      if (firstDay.isBefore(today)) firstDay = today;
      final end = event.endAt;
      var lastDay = end != null && end.isAfter(start)
          ? DateUtils.dateOnly(end)
          : firstDay;
      if (!lastDay.isBefore(rangeEnd)) {
        lastDay = DateUtils.addDaysToDate(rangeEnd, -1);
      }

      for (
        var day = firstDay;
        !day.isAfter(lastDay);
        day = DateUtils.addDaysToDate(day, 1)
      ) {
        map.putIfAbsent(day, () => []).add(event);
      }
    }
    return map;
  }

  List<EventItem> _getEventsForDate(DateTime date) =>
      (_eventsByDay[DateUtils.dateOnly(date)] ?? [])
          .where(CityService.instance.isInSelectedCity)
          .toList();

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getMonthName(DateTime date, LocalizationService loc) {
    final monthsRu = [
      'Январь',
      'Февраль',
      'Март',
      'Апрель',
      'Май',
      'Июнь',
      'Июль',
      'Август',
      'Сентябрь',
      'Октябрь',
      'Ноябрь',
      'Декабрь',
    ];
    final monthsKk = [
      'Қаңтар',
      'Ақпан',
      'Наурыз',
      'Сәуір',
      'Мамыр',
      'Маусым',
      'Шілде',
      'Тамыз',
      'Қыркүйек',
      'Қазан',
      'Қараша',
      'Желтоқсан',
    ];
    final monthsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return '${monthsKk[idx]} ${date.year}';
    if (loc.currentLanguage == 'en') return '${monthsEn[idx]} ${date.year}';
    return '${monthsRu[idx]} ${date.year}';
  }

  String _getMonthGenitive(DateTime date, LocalizationService loc) {
    final monthsRu = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];
    final monthsKk = [
      'қаңтар',
      'ақпан',
      'наурыз',
      'сәуір',
      'мамыр',
      'маусым',
      'шілде',
      'тамыз',
      'қыркүйек',
      'қазан',
      'қараша',
      'желтоқсан',
    ];
    final monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return monthsKk[idx];
    if (loc.currentLanguage == 'en') return monthsEn[idx];
    return monthsRu[idx];
  }

  String _getShortMonth(DateTime date, LocalizationService loc) {
    final shortRu = [
      'ЯНВ',
      'ФЕВ',
      'МАР',
      'АПР',
      'МАЙ',
      'ИЮН',
      'ИЮЛ',
      'АВГ',
      'СЕН',
      'ОКТ',
      'НОЯ',
      'ДЕК',
    ];
    final shortKk = [
      'ҚАҢ',
      'АҚП',
      'НАУ',
      'СӘУ',
      'МАМ',
      'МАУ',
      'ШІЛ',
      'ТАМ',
      'ҚЫР',
      'ҚАЗ',
      'ҚАР',
      'ЖЕЛ',
    ];
    final shortEn = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return shortKk[idx];
    if (loc.currentLanguage == 'en') return shortEn[idx];
    return shortRu[idx];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([LocalizationService.instance, CityService.instance]),
      builder: (context, _) {
        final loc = LocalizationService.instance;
        final dayEvents = _getEventsForDate(selectedDate);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Icon(
                          Icons.calendar_month,
                          color: AppColors.primaryLight,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.tr('calendar_header'),
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                          ),
                          Text(
                            _getMonthName(selectedDate, loc),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const LanguageSelectorDropdown(compact: true),
                    ],
                  ),
                ),

                // Horizontal Date Strips Selector (starting from today)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: days.map((date) {
                      final isSelected = _isSameDay(selectedDate, date);
                      final isToday = _isSameDay(today, date);
                      final eventsCount = _getEventsForDate(date).length;
                      final hasEvents = eventsCount > 0;

                      return GestureDetector(
                        onTap: () => setState(() => selectedDate = date),
                        child: Container(
                          width: 62,
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryLight
                                  : (isToday
                                        ? AppColors.emerald
                                        : AppColors.cardBorder),
                              width: isToday && !isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                isToday
                                    ? (loc.currentLanguage == 'kk'
                                          ? 'БҮГІН'
                                          : (loc.currentLanguage == 'en'
                                                ? 'TODAY'
                                                : 'СЕГОДНЯ'))
                                    : _getShortMonth(date, loc),
                                style: TextStyle(
                                  color: isToday
                                      ? AppColors.emerald
                                      : AppColors.textMuted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${date.day}',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: hasEvents
                                      ? (isSelected
                                            ? Colors.white
                                            : AppColors.emerald)
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 12),

                // Day Summary Banner
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${selectedDate.day} ${_getMonthGenitive(selectedDate, loc)}',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.chipBackground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          dayEvents.isEmpty
                              ? (loc.currentLanguage == 'kk'
                                    ? '0 оқиға'
                                    : (loc.currentLanguage == 'en'
                                          ? '0 events'
                                          : '0 событий'))
                              : '${dayEvents.length} ${loc.currentLanguage == "kk" ? "оқиға" : (loc.currentLanguage == "en" ? "event(s)" : "событие(й)")}',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Timeline Events List
                Expanded(
                  child: _loading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryLight,
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadEvents,
                          color: AppColors.primaryLight,
                          child: _hasError
                              ? _buildMessageList(
                                  icon: Icons.cloud_off_outlined,
                                  title: loc.tr('calendar_load_error'),
                                  action: TextButton.icon(
                                    onPressed: _loadEvents,
                                    icon: Icon(
                                      Icons.refresh,
                                      color: AppColors.primaryLight,
                                    ),
                                    label: Text(
                                      loc.tr('retry'),
                                      style: TextStyle(
                                        color: AppColors.primaryLight,
                                      ),
                                    ),
                                  ),
                                )
                              : dayEvents.isNotEmpty
                              ? ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  itemCount: dayEvents.length,
                                  itemBuilder: (context, index) {
                                    final event = dayEvents[index];
                                    return _buildTimelineCard(
                                      time: event.time.isNotEmpty
                                          ? event.time
                                          : '10:00',
                                      event: event,
                                      onTap: () =>
                                          widget.onEventSelected(event),
                                    );
                                  },
                                )
                              : _buildMessageList(
                                  icon: Icons.event_available_outlined,
                                  title: loc.tr('no_events_day'),
                                  subtitle: loc.tr('create_hint'),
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

  Widget _buildMessageList({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? action,
  }) {
    // A ListView (not a plain Column) so pull-to-refresh works on the empty/error states too.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        Container(
          margin: const EdgeInsets.only(top: 40),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.textMuted, size: 48),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: 12), action],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineCard({
    required String time,
    required EventItem event,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Text(
                  time,
                  style: TextStyle(
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Container(width: 2, height: 90, color: AppColors.cardBorder),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            event.categories.isNotEmpty
                                ? event.categoryLabels.first
                                : 'Ивент',
                            style: TextStyle(
                              color: AppColors.primaryLight,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          event.price,
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.title,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textMuted,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
