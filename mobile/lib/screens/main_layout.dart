import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/clock_service.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';
import 'calendar_screen.dart';
import 'event_details_screen.dart';
import 'favorites_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  EventItem? _selectedEvent;

  void _navigateToDetails(EventItem event) {
    setState(() {
      _selectedEvent = event;
    });
  }

  void _clearSelectedEvent() {
    setState(() {
      _selectedEvent = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    // каждую минуту перестраиваем экраны, чтобы «Через 3 дня» / «Сегодня в 19:00» шли в ногу со временем
    return AnimatedBuilder(
      animation: ClockService.instance,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_selectedEvent != null) {
      return EventDetailsScreen(
        event: _selectedEvent!,
        onBack: _clearSelectedEvent,
      );
    }

    final screens = [
      FeedScreen(onEventSelected: _navigateToDetails),
      CalendarScreen(onEventSelected: _navigateToDetails),
      FavoritesScreen(onEventSelected: _navigateToDetails),
      ProfileScreen(onOpenFavorites: () => setState(() => _currentIndex = 2)),
    ];

    return AnimatedBuilder(
      animation: LocalizationService.instance,
      builder: (context, _) {
        final loc = LocalizationService.instance;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: IndexedStack(index: _currentIndex, children: screens),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.cardBorder, width: 1),
              ),
            ),
            // Above the system navigation buttons / home indicator.
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      index: 0,
                      icon: Icons.explore_outlined,
                      activeIcon: Icons.explore,
                      label: loc.tr('nav_feed'),
                    ),
                    _buildNavItem(
                      index: 1,
                      icon: Icons.calendar_month_outlined,
                      activeIcon: Icons.calendar_month,
                      label: loc.tr('nav_calendar'),
                    ),
                    _buildNavItem(
                      index: 2,
                      icon: Icons.bookmark_border,
                      activeIcon: Icons.bookmark,
                      label: loc.tr('nav_favorites'),
                    ),
                    _buildNavItem(
                      index: 3,
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings,
                      label: loc.tr('nav_settings'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedEvent = null;
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppColors.primaryLight : AppColors.textMuted,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.primaryLight : AppColors.textMuted,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
