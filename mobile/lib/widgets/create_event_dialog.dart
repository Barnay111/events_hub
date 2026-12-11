import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../services/mock_data.dart';
import '../theme/app_theme.dart';

class CreateEventModal extends StatefulWidget {
  final VoidCallback? onEventCreated;

  const CreateEventModal({super.key, this.onEventCreated});

  @override
  State<CreateEventModal> createState() => _CreateEventModalState();
}

class _CreateEventModalState extends State<CreateEventModal> {
  final _titleController = TextEditingController();
  final _organizerController = TextEditingController(text: 'Алуа Серікқызы (Kyzylorda Hub)');
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController(text: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?q=80&w=800');

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);

  String selectedCategory = 'Концерты';
  String selectedFormat = 'Офлайн';
  bool isFree = true;
  bool hasCertificate = false;
  bool hasPrizes = false;
  bool isSubmitting = false;

  final List<String> availableCategories = [
    'Концерты',
    'IT & Инновации',
    'Гранты & Бизнес',
    'Образование',
    'Спорт',
    'Культура'
  ];

  String _formatDate(DateTime date) {
    const months = [
      '',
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
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime(2035),
      locale: const Locale('ru', 'RU'),
      helpText: 'Выберите дату мероприятия',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.cardElevated,
              onSurface: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Выберите время проведения',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                surface: AppColors.cardElevated,
                onSurface: Colors.white,
              ),
              timePickerTheme: TimePickerThemeData(
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                dialBackgroundColor: AppColors.card,
                dialHandColor: AppColors.primary,
                dialTextColor: Colors.white,
                hourMinuteColor: AppColors.card,
                hourMinuteTextColor: Colors.white,
                dayPeriodTextColor: Colors.white,
                dayPeriodColor: AppColors.card,
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _submitEvent() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Пожалуйста, введите название мероприятия')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    final newEvent = EventItem(
      id: 'event-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descController.text.trim().isNotEmpty
          ? _descController.text.trim()
          : 'Новое актуальное мероприятие в городе Кызылорда.',
      imageUrl: _imageController.text.trim().isNotEmpty
          ? _imageController.text.trim()
          : 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?q=80&w=800',
      organizerName: _organizerController.text.trim().isNotEmpty
          ? _organizerController.text.trim()
          : 'Организатор Кызылорда',
      city: 'Кызылорда',
      location: _locationController.text.trim().isNotEmpty
          ? _locationController.text.trim()
          : 'Өнер орталығы, ул. Султана Бейбарыса 10а',
      format: selectedFormat,
      startAt: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, _selectedTime.hour, _selectedTime.minute),
      price: isFree ? 'Бесплатно' : (_priceController.text.trim().isNotEmpty ? '${_priceController.text.trim()} ₸' : 'от 2 000 ₸'),
      isFree: isFree,
      hasCertificate: hasCertificate,
      hasPrizes: hasPrizes,
      isOpenRegistration: true,
      categories: [selectedCategory],
      tags: ['#${selectedCategory.replaceAll(' ', '')}', '#Кызылорда', '#Ивент'],
      publicationStatus: 'PENDING_REVIEW',
    );

    // 1. Add to local seed lists
    MockDataService.feedEvents.insert(0, newEvent);
    MockDataService.organizerEvents.insert(0, newEvent);

    // 2. Post to backend DB REST API
    await ApiService.instance.createEvent(newEvent);

    setState(() => isSubmitting = false);

    if (mounted) {
      Navigator.pop(context);
      widget.onEventCreated?.call();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Мероприятие создано и успешно отправлено на модерацию в БД!'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Top Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.dashboard_customize_outlined, color: AppColors.primaryLight, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Панель Организатора',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.card,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                  ),
                ),
              ],
            ),
          ),

          const Divider(color: AppColors.cardBorder, height: 24),

          // Form Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ОСНОВНАЯ ИНФОРМАЦИЯ', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  const SizedBox(height: 8),

                  _buildTextField(_titleController, 'Название мероприятия (например: Концерт Кайрата Нуртаса)'),
                  const SizedBox(height: 10),
                  _buildTextField(_organizerController, 'Организатор / Студия (например: Kyzylorda Hub / MuzZone)'),
                  const SizedBox(height: 10),
                  _buildTextField(_descController, 'Описание и программа события...', maxLines: 3),

                  const SizedBox(height: 16),

                  const Text('КАТЕГОРИЯ И ФОРМАТ', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedCategory,
                              dropdownColor: AppColors.card,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              items: availableCategories.map((val) {
                                return DropdownMenuItem(value: val, child: Text(val));
                              }).toList(),
                              onChanged: (val) => setState(() => selectedCategory = val!),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedFormat,
                              dropdownColor: AppColors.card,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              items: ['Офлайн', 'Онлайн', 'Гибрид'].map((val) {
                                return DropdownMenuItem(value: val, child: Text(val));
                              }).toList(),
                              onChanged: (val) => setState(() => selectedFormat = val!),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const Text('ДАТА И МЕСТО ПРОВЕДЕНИЯ', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildPickerCard(
                        label: 'ДАТА',
                        value: _formatDate(_selectedDate),
                        icon: Icons.calendar_month_rounded,
                        onTap: _pickDate,
                      ),
                      const SizedBox(width: 10),
                      _buildPickerCard(
                        label: 'ВРЕМЯ',
                        value: _formatTime(_selectedTime),
                        icon: Icons.access_time_filled_rounded,
                        onTap: _pickTime,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildTextField(_locationController, 'Адрес (например: Кайсар Арена / Өнер орталығы)'),
                  const SizedBox(height: 10),
                  _buildTextField(_imageController, 'Ссылка на обложку / афишу (URL)'),

                  const SizedBox(height: 16),

                  const Text('СТОИМОСТЬ И ОПЦИИ', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  const SizedBox(height: 8),

                  Material(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Бесплатное участие', style: TextStyle(color: Colors.white, fontSize: 13)),
                          subtitle: const Text('Вход без покупки билетов', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                          activeThumbColor: AppColors.emerald,
                          activeTrackColor: AppColors.emerald.withValues(alpha: 0.4),
                          value: isFree,
                          onChanged: (val) => setState(() => isFree = val),
                        ),
                        if (!isFree) ...[
                          const Divider(color: AppColors.cardBorder, height: 1),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: _buildTextField(_priceController, 'Цена билета (например: 5000)'),
                          ),
                        ],
                        const Divider(color: AppColors.cardBorder, height: 1),
                        SwitchListTile(
                          title: const Text('Выдача сертификатов', style: TextStyle(color: Colors.white, fontSize: 13)),
                          activeThumbColor: AppColors.emerald,
                          activeTrackColor: AppColors.emerald.withValues(alpha: 0.4),
                          value: hasCertificate,
                          onChanged: (val) => setState(() => hasCertificate = val),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),

          // Action Button Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.cardBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: isSubmitting ? null : _submitEvent,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: isSubmitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.send_rounded, color: Colors.white, size: 16),
                                SizedBox(width: 6),
                                Text('Опубликовать', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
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
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildPickerCard({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: AppColors.primary.withValues(alpha: 0.15),
          highlightColor: AppColors.primary.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primaryLight, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.expand_more_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _organizerController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }
}
