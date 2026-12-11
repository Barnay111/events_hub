import 'localization_service.dart';

/// Подписи дат мероприятий на текущем языке приложения, считаемые от реального времени.
class EventDateFormat {
  EventDateFormat._();

  static const _monthsGenRu = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
  static const _monthsKk = ['қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым', 'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан'];
  static const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  static String get _lang => LocalizationService.instance.currentLanguage;

  static String _month(DateTime d) {
    final i = d.month - 1;
    switch (_lang) {
      case 'kk':
        return _monthsKk[i];
      case 'en':
        return _monthsEn[i];
      default:
        return _monthsGenRu[i];
    }
  }

  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// «18 декабря», без года.
  static String dayMonth(DateTime d) => '${d.day} ${_month(d)}';

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// Разница в календарных днях (а не в 24-часовых интервалах).
  static int calendarDaysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// «18 декабря 2026», «18 – 19 декабря 2026», «30 ноября – 2 декабря 2026».
  static String dateRange(DateTime start, DateTime? end) {
    if (end == null || _sameDay(start, end) || end.isBefore(start)) {
      return '${dayMonth(start)} ${start.year}';
    }
    if (start.year != end.year) {
      return '${dayMonth(start)} ${start.year} – ${dayMonth(end)} ${end.year}';
    }
    if (start.month != end.month) {
      return '${dayMonth(start)} – ${dayMonth(end)} ${end.year}';
    }
    return '${start.day} – ${end.day} ${_month(end)} ${end.year}';
  }

  /// «10:00», либо «10:00 – 20:00», если мероприятие заканчивается в тот же день.
  static String timeRange(DateTime start, DateTime? end) {
    if (end != null && _sameDay(start, end) && end.isAfter(start)) {
      return '${time(start)} – ${time(end)}';
    }
    return time(start);
  }

  /// Без даты окончания считаем, что мероприятие длится 2 часа.
  static DateTime effectiveEnd(DateTime start, DateTime? end) =>
      (end != null && end.isAfter(start)) ? end : start.add(const Duration(hours: 2));

  static bool hasEnded(DateTime start, DateTime? end, DateTime now) => !effectiveEnd(start, end).isAfter(now);

  /// Сколько осталось до начала: «Через 45 мин», «Сегодня в 19:00», «Завтра в 10:00»,
  /// «Через 5 дней», «Идёт сейчас», «Завершилось».
  static String countdown(DateTime start, DateTime? end, DateTime now) {
    final lang = _lang;
    if (hasEnded(start, end, now)) {
      return const {'ru': 'Завершилось', 'kk': 'Аяқталды', 'en': 'Ended'}[lang] ?? 'Завершилось';
    }
    if (!start.isAfter(now)) {
      return const {'ru': 'Идёт сейчас', 'kk': 'Қазір өтіп жатыр', 'en': 'Happening now'}[lang] ?? 'Идёт сейчас';
    }

    final minutes = start.difference(now).inMinutes;
    if (minutes < 60) {
      final m = minutes < 1 ? 1 : minutes;
      switch (lang) {
        case 'kk':
          return '$m мин кейін';
        case 'en':
          return 'In $m min';
        default:
          return 'Через $m мин';
      }
    }

    final days = calendarDaysBetween(now, start);
    final t = time(start);
    if (days == 0) {
      switch (lang) {
        case 'kk':
          return 'Бүгін $t';
        case 'en':
          return 'Today at $t';
        default:
          return 'Сегодня в $t';
      }
    }
    if (days == 1) {
      switch (lang) {
        case 'kk':
          return 'Ертең $t';
        case 'en':
          return 'Tomorrow at $t';
        default:
          return 'Завтра в $t';
      }
    }
    switch (lang) {
      case 'kk':
        return '$days күннен кейін';
      case 'en':
        return 'In $days days';
      default:
        return 'Через $days ${_ruDays(days)}';
    }
  }

  /// Подпись дедлайна регистрации: «15 декабря, 23:59» или «Регистрация закрыта».
  static String deadline(DateTime deadline, DateTime now) {
    if (deadline.isBefore(now)) {
      return const {'ru': 'Регистрация закрыта', 'kk': 'Тіркеу жабық', 'en': 'Registration closed'}[_lang] ??
          'Регистрация закрыта';
    }
    return '${dayMonth(deadline)}, ${time(deadline)}';
  }

  /// «Регистрация до 15 декабря» / «Осталось 3 дня на регистрацию».
  static String untilDeadline(DateTime deadline, DateTime now) {
    final lang = _lang;
    final days = calendarDaysBetween(now, deadline);
    if (deadline.isBefore(now)) return EventDateFormat.deadline(deadline, now);
    if (days == 0) {
      switch (lang) {
        case 'kk':
          return 'Тіркеу бүгін ${time(deadline)} дейін';
        case 'en':
          return 'Registration closes today at ${time(deadline)}';
        default:
          return 'Регистрация до ${time(deadline)} сегодня';
      }
    }
    switch (lang) {
      case 'kk':
        return 'Тіркеуге $days күн қалды';
      case 'en':
        return '$days ${days == 1 ? 'day' : 'days'} left to register';
      default:
        return '${days == 1 ? 'Остался' : 'Осталось'} $days ${_ruDays(days)} на регистрацию';
    }
  }

  static String _ruDays(int n) {
    final mod10 = n % 10, mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return 'день';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return 'дня';
    return 'дней';
  }
}
