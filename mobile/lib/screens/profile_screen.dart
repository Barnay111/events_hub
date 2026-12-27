import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../services/localization_service.dart';
import '../services/theme_service.dart';
import '../theme/app_theme.dart';
import '../widgets/city_selector.dart';
import '../widgets/language_selector.dart';

/// Настройки приложения. Аккаунта в мобильном приложении нет: город, язык
/// и избранное хранятся на устройстве.
class ProfileScreen extends StatefulWidget {
  /// Opens the Favorites tab; the card is not tappable when null.
  final VoidCallback? onOpenFavorites;

  const ProfileScreen({super.key, this.onOpenFavorites});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([LocalizationService.instance, FavoritesService.instance]),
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
                          Text(
                            'TOLQYN',
                            style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                          ),
                          const CitySelectorDropdown(),
                        ],
                      ),
                      const Spacer(),
                      const LanguageSelectorDropdown(compact: true),
                    ],
                  ),

              const SizedBox(height: 16),

              // Favorites shortcut
              _buildFavoritesCard(loc, FavoritesService.instance.count),

              const SizedBox(height: 20),

              // Section: НАСТРОЙКИ ПРИЛОЖЕНИЯ
              Text(loc.tr('settings_app').toUpperCase(), style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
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
                        Icon(Icons.translate, color: AppColors.textMuted, size: 18),
                        const SizedBox(width: 10),
                        Text(loc.tr('app_language'), style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
                      ],
                    ),
                    const LanguageSelectorDropdown(compact: false),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Theme: system / light / dark
              Container(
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
                        Icon(Icons.palette_outlined, color: AppColors.textMuted, size: 18),
                        const SizedBox(width: 10),
                        Text(loc.tr('app_theme'), style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.cardElevated,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _buildThemeOption(ThemeMode.system, Icons.brightness_auto_outlined, loc.tr('theme_system')),
                          _buildThemeOption(ThemeMode.light, Icons.light_mode_outlined, loc.tr('theme_light')),
                          _buildThemeOption(ThemeMode.dark, Icons.dark_mode_outlined, loc.tr('theme_dark')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Contacts: support channels (same as on the website and in the legal pages)
              Text(loc.tr('contact_section').toUpperCase(), style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.chat_outlined, loc.tr('contact_whatsapp'), () => _openUrl(ApiService.whatsappUrl),
                  subtitle: ApiService.supportPhoneDisplay),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.phone_outlined, loc.tr('contact_call'), () => _openUrl('tel:${ApiService.supportPhone}'),
                  subtitle: ApiService.supportPhoneDisplay),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.mail_outline, loc.tr('contact_email'), () => _openUrl('mailto:${ApiService.supportEmail}'),
                  subtitle: ApiService.supportEmail),

              const SizedBox(height: 24),

              // Legal: required for App Store / Google Play review
              Text(loc.tr('legal_section').toUpperCase(), style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.privacy_tip_outlined, loc.tr('privacy_policy'), () => _openUrl(ApiService.legalUrl('privacy', loc.currentLanguage))),
              const SizedBox(height: 10),
              _buildLinkRow(Icons.description_outlined, loc.tr('terms_of_use'), () => _openUrl(ApiService.legalUrl('terms', loc.currentLanguage))),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildThemeOption(ThemeMode mode, IconData icon, String label) {
    final selected = ThemeService.instance.mode == mode;
    final color = selected ? Colors.white : AppColors.textSecondary;
    return Expanded(
      child: GestureDetector(
        onTap: () => ThemeService.instance.setMode(mode),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: color, fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkRow(IconData icon, String title, VoidCallback onTap, {String? subtitle}) {
    final color = AppColors.textPrimary;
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
            Icon(icon, color: AppColors.textMuted, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 14)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(LocalizationService.instance.tr('link_open_error'))));
    }
  }

  Widget _buildFavoritesCard(LocalizationService loc, int count) {
    final subtitle = count == 0 ? loc.tr('fav_card_empty') : savedEventsLabel(count, loc.currentLanguage);
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: const Key('favorites_card'),
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onOpenFavorites,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Icon(count == 0 ? Icons.bookmark_outline : Icons.bookmark, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.tr('fav_card_title'),
                        style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.3)),
                  ],
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('$count',
                      style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ],
              if (widget.onOpenFavorites != null) ...[
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: AppColors.textMuted, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "3 события" / "3 іс-шара" / "3 events" for the favorites card.
String savedEventsLabel(int n, String lang) {
  switch (lang.toLowerCase()) {
    case 'kk':
      return '$n іс-шара сақталды';
    case 'en':
      return n == 1 ? '1 saved event' : '$n saved events';
    default:
      final mod10 = n % 10, mod100 = n % 100;
      final word = (mod10 == 1 && mod100 != 11)
          ? 'событие'
          : (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14))
              ? 'события'
              : 'событий';
      return 'Сохранено: $n $word';
  }
}
