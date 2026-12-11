import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/localization_service.dart';
import '../services/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/city_selector.dart';
import '../widgets/create_event_dialog.dart';
import '../widgets/language_selector.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isOrganizerRole = true;
  String selectedLanguage = 'Рус';
  bool pushNotifications = true;
  List<String> interests = ['#IT', '#Хакатоны', '#Гранты', '#Карьера'];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final loc = LocalizationService.instance;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            )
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
                          const Text(
                            'TOLQYN',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                          ),
                          const CitySelectorDropdown(),
                        ],
                      ),
                      const Spacer(),
                      const LanguageSelectorDropdown(compact: true),
                      const SizedBox(width: 8),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 20),
                      ),
                    ],
                  ),

              const SizedBox(height: 16),

              // User Profile Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Avatar with Green Verified Badge
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=200',
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: const BoxDecoration(
                                  color: AppColors.emerald,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'Алуа Серікқызы',
                                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('JasTech', style: TextStyle(color: AppColors.primaryLight, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text('alua.tech@eventhub.kz', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.cardBorder),
                                    ),
                                    child: Row(
                                      children: const [
                                        Icon(Icons.location_on_outlined, color: AppColors.textMuted, size: 12),
                                        SizedBox(width: 4),
                                        Text('Кызылорда', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                                        Icon(Icons.arrow_drop_down, color: AppColors.textMuted, size: 14),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.chipBackground,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: const [
                                        Icon(Icons.circle, color: AppColors.emerald, size: 6),
                                        SizedBox(width: 4),
                                        Text('Организатор', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Role Switcher Segment Button
                    Container(
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => isOrganizerRole = false),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: !isOrganizerRole ? AppColors.card : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Участник',
                                  style: TextStyle(
                                    color: !isOrganizerRole ? Colors.white : AppColors.textMuted,
                                    fontWeight: !isOrganizerRole ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => isOrganizerRole = true),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isOrganizerRole ? AppColors.cardElevated : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isOrganizerRole ? Border.all(color: AppColors.cardBorder) : null,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.stars, color: isOrganizerRole ? AppColors.primaryLight : AppColors.textMuted, size: 14),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Организатор',
                                      style: TextStyle(
                                        color: isOrganizerRole ? Colors.white : AppColors.textMuted,
                                        fontWeight: isOrganizerRole ? FontWeight.bold : FontWeight.normal,
                                        fontSize: 13,
                                      ),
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

              const SizedBox(height: 14),

              // Counter Stats Grid (3 cards)
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.bookmark_outline,
                      value: '12',
                      label: 'В избранном',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.trending_up,
                      iconColor: AppColors.emerald,
                      value: '3',
                      label: 'Регистрации',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.calendar_month_outlined,
                      value: '2',
                      label: 'События',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Section: КАБИНЕТ ОРГАНИЗАТОРА
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.circle, color: AppColors.primaryLight, size: 8),
                      SizedBox(width: 6),
                      Text(
                        'КАБИНЕТ ОРГАНИЗАТОРА',
                        style: TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                    ],
                  ),
                  Text('Аналитика', style: TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),

              const SizedBox(height: 10),

              // Create Event Callout Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Организуете новый ивент?',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Митап, хакатон или воркшоп в Кызыло...',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (context) => const CreateEventModal(),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.add, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('Создать', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Organizer Events Status List
              ...MockDataService.organizerEvents.map((event) {
                final isPublished = event.publicationStatus == 'PUBLISHED';
                final isPending = event.publicationStatus == 'PENDING_REVIEW';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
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
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isPublished
                                      ? AppColors.emerald.withValues(alpha: 0.2)
                                      : (isPending ? Colors.amber.withValues(alpha: 0.2) : AppColors.chipBackground),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isPublished ? '✓ Опубликовано' : (isPending ? '⏳ На модерации' : '📝 Черновик'),
                                  style: TextStyle(
                                    color: isPublished ? AppColors.emerald : (isPending ? Colors.amber : AppColors.textSecondary),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isPublished) ...[
                                const SizedBox(width: 8),
                                const Text('ID: #KZ-982', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              ],
                              if (isPending) ...[
                                const SizedBox(width: 8),
                                const Text('11:20 сегодня', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              ],
                            ],
                          ),
                          const Icon(Icons.more_vert, color: AppColors.textMuted, size: 18),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.title,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 6),

                      if (isPublished)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.visibility_outlined, color: AppColors.textMuted, size: 14),
                              const SizedBox(width: 4),
                              Text('${event.viewsCount} просмотра', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              const SizedBox(width: 16),
                              const Icon(Icons.group_outlined, color: AppColors.emerald, size: 14),
                              const SizedBox(width: 4),
                              Text('${event.registrationsCount} регистраций', style: const TextStyle(color: AppColors.emerald, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),

                      if (isPending)
                        Text(
                          event.description,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),

                      if (!isPublished && !isPending)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(event.description, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Row(
                                children: const [
                                  Text('Продолжить', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                  SizedBox(width: 4),
                                  Icon(Icons.arrow_forward, color: Colors.white, size: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 20),

              // Section: ИНТЕРЕСЫ ПРОФИЛЯ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('ИНТЕРЕСЫ ПРОФИЛЯ', style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  Text('Умная лента', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...interests.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tag, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => setState(() => interests.remove(tag)),
                              child: const Icon(Icons.close, color: Colors.white, size: 14),
                            ),
                          ],
                        ),
                      );
                    }),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.add, color: AppColors.textSecondary, size: 14),
                          SizedBox(width: 4),
                          Text('Добавить интерес', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Section: НАСТРОЙКИ АККАУНТА
              Text(loc.tr('settings_app').toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              const SizedBox(height: 10),

              // Language Row Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.translate, color: AppColors.textMuted, size: 18),
                        const SizedBox(width: 10),
                        Text(loc.tr('app_language'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
                      ],
                    ),
                    const LanguageSelectorDropdown(compact: false),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Notifications Toggle Row
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined, color: AppColors.textMuted, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Дедлайны и анонсы', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
                          Text('Push-уведомления за 24 ч до хакатона', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        ],
                      ),
                    ),
                    Switch(
                      value: pushNotifications,
                      activeThumbColor: AppColors.primaryLight,
                      activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                      onChanged: (val) => setState(() => pushNotifications = val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Security & Sessions Row
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.textMuted, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Безопасность и сессии', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14)),
                          Text('1 активное устройство · JWT валиден', style: TextStyle(color: AppColors.emerald, fontSize: 11, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Legal: required for App Store / Google Play review
              Text(loc.tr('legal_section').toUpperCase(), style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.privacy_tip_outlined, loc.tr('privacy_policy'), () => _openUrl(ApiService.privacyPolicyUrl)),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.description_outlined, loc.tr('terms_of_use'), () => _openUrl(ApiService.termsUrl)),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.person_remove_outlined, loc.tr('delete_account'), () => _showDeleteAccountDialog(context), destructive: true),

              const SizedBox(height: 16),

              // Logout Button (Red Tinted Container)
              GestureDetector(
                onTap: () => _showLogoutConfirmationDialog(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A1215),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF4C1D24)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.logout_rounded, color: Color(0xFFF87171), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        loc.tr('logout'),
                        style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildLinkRow(IconData icon, String title, VoidCallback onTap, {bool destructive = false}) {
    final color = destructive ? const Color(0xFFF87171) : Colors.white;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: destructive ? color : AppColors.textMuted, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 14))),
            const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(LocalizationService.instance.tr('link_open_error'))));
    }
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final loc = LocalizationService.instance;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(loc.tr('delete_account_title'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(loc.tr('delete_account_message'), style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(loc.tr('btn_cancel'), style: const TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openUrl(ApiService.deleteAccountUrl);
            },
            child: Text(loc.tr('delete_account_btn'), style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    final loc = LocalizationService.instance;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Warning / Logout badge icon
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A1215),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF4C1D24), width: 1.5),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFF87171),
                    size: 26,
                  ),
                ),
                const SizedBox(height: 18),

                // Title
                Text(
                  loc.tr('logout_confirm_title'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Description
                Text(
                  loc.tr('logout_confirm_message'),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(dialogContext),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            loc.tr('btn_cancel'),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(dialogContext);
                          widget.onLogout();
                        },
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.logout_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                loc.tr('logout_confirm_btn'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    Color iconColor = AppColors.primaryLight,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}
