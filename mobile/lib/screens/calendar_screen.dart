import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/localization_service.dart';
import '../services/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/language_selector.dart';

class CalendarScreen extends StatefulWidget {
  final Function(EventItem) onEventSelected;

  const CalendarScreen({super.key, required this.onEventSelected});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime today;
  late List<DateTime> days;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    today = DateTime(now.year, now.month, 9);
    days = List.generate(30, (index) => today.add(Duration(days: index)));
    selectedDate = today;
  }

  List<EventItem> _getEventsForDate(DateTime date) {
    final day = date.day;
    return MockDataService.feedEvents.where((event) {
      if (day == 9) return event.id == 'mouldir-mahabat-1';
      if (day == 18 || day == 19) return event.id == 'kz-982';
      if (day == 21) return event.id == 'oner-kyrandary-1';
      if (day == 22) return event.id == 'sport-marathon-1';
      if (day == 24) return event.id == 'bekezhanov-theatre-2';
      if (day == 25) return event.id == 'jas-start-1';
      if (day == 28) return event.id == 'syr-sazy-3' || event.id == 'spring-boot-2';
      if (day == 29) return event.id == 'sport-chess-2';
      if (day == 30) return event.id == 'robofest-4';
      return false;
    }).toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getMonthName(DateTime date, LocalizationService loc) {
    final monthsRu = ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'];
    final monthsKk = ['Қаңтар', 'Ақпан', 'Наурыз', 'Сәуір', 'Мамыр', 'Маусым', 'Шілде', 'Тамыз', 'Қыркүйек', 'Қазан', 'Қараша', 'Желтоқсан'];
    final monthsEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return '${monthsKk[idx]} ${date.year}';
    if (loc.currentLanguage == 'en') return '${monthsEn[idx]} ${date.year}';
    return '${monthsRu[idx]} ${date.year}';
  }

  String _getMonthGenitive(DateTime date, LocalizationService loc) {
    final monthsRu = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
    final monthsKk = ['қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым', 'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан'];
    final monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return monthsKk[idx];
    if (loc.currentLanguage == 'en') return monthsEn[idx];
    return monthsRu[idx];
  }

  String _getShortMonth(DateTime date, LocalizationService loc) {
    final shortRu = ['ЯНВ', 'ФЕВ', 'МАР', 'АПР', 'МАЙ', 'ИЮН', 'ИЮЛ', 'АВГ', 'СЕН', 'ОКТ', 'НОЯ', 'ДЕК'];
    final shortKk = ['ҚАҢ', 'АҚП', 'НАУ', 'СӘУ', 'МАМ', 'МАУ', 'ШІЛ', 'ТАМ', 'ҚЫР', 'ҚАЗ', 'ҚАР', 'ЖЕЛ'];
    final shortEn = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

    final idx = date.month - 1;
    if (loc.currentLanguage == 'kk') return shortKk[idx];
    if (loc.currentLanguage == 'en') return shortEn[idx];
    return shortRu[idx];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocalizationService.instance,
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        child: const Icon(Icons.calendar_month, color: AppColors.primaryLight, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(loc.tr('calendar_header'), style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                          Text(_getMonthName(selectedDate, loc), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                            color: isSelected ? AppColors.primary : AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryLight : (isToday ? AppColors.emerald : AppColors.cardBorder),
                              width: isToday && !isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                isToday ? (loc.currentLanguage == 'kk' ? 'БҮГІН' : (loc.currentLanguage == 'en' ? 'TODAY' : 'СЕГОДНЯ')) : _getShortMonth(date, loc),
                                style: TextStyle(
                                  color: isToday ? AppColors.emerald : AppColors.textMuted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${date.day}',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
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
                                      ? (isSelected ? Colors.white : AppColors.emerald)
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
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '${selectedDate.day} ${_getMonthGenitive(selectedDate, loc)}',
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.chipBackground,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          dayEvents.isEmpty
                              ? (loc.currentLanguage == 'kk' ? '0 оқиға' : (loc.currentLanguage == 'en' ? '0 events' : '0 событий'))
                              : '${dayEvents.length} ${loc.currentLanguage == "kk" ? "оқиға" : (loc.currentLanguage == "en" ? "event(s)" : "событие(й)")}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Timeline Events List
                Expanded(
                  child: dayEvents.isNotEmpty
                      ? ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: dayEvents.length,
                          itemBuilder: (context, index) {
                            final event = dayEvents[index];
                            return _buildTimelineCard(
                              time: event.time.isNotEmpty ? event.time : '10:00',
                              event: event,
                              onTap: () => widget.onEventSelected(event),
                            );
                          },
                        )
                      : ListView(
                          physics: const BouncingScrollPhysics(),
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
                                  const Icon(Icons.event_available_outlined, color: AppColors.textMuted, size: 48),
                                  const SizedBox(height: 12),
                                  Text(
                                    loc.tr('no_events_day'),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    loc.tr('create_hint'),
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                                    textAlign: TextAlign.center,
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
        );
      },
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
                  style: const TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 2,
                  height: 90,
                  color: AppColors.cardBorder,
                ),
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
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            event.categories.isNotEmpty ? event.categories.first : 'Ивент',
                            style: const TextStyle(color: AppColors.primaryLight, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          event.price,
                          style: const TextStyle(color: AppColors.emerald, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.organizerName,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 12),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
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
