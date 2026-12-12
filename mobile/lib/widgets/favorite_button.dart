import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/favorites_service.dart';
import '../theme/app_theme.dart';

/// Кнопка-закладка: добавляет событие в локальное избранное или убирает из него.
class FavoriteButton extends StatelessWidget {
  final EventItem event;
  final double size;
  final double iconSize;
  final double radius;
  final Color background;
  final Color inactiveColor;

  const FavoriteButton({
    super.key,
    required this.event,
    this.size = 36,
    this.iconSize = 18,
    this.radius = 10,
    this.background = const Color(0x99000000),
    this.inactiveColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) {
        final saved = favorites.isFavorite(event.id);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => favorites.toggle(event),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              color: saved ? AppColors.primaryLight : inactiveColor,
              size: iconSize,
            ),
          ),
        );
      },
    );
  }
}
