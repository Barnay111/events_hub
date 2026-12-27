import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/localization_service.dart';
import '../theme/app_theme.dart';

/// Round photo of a performer, or their initials when there is no photo (or it fails to load).
class PerformerAvatar extends StatelessWidget {
  final Performer performer;
  final double size;

  const PerformerAvatar({super.key, required this.performer, this.size = 44});

  String get _initials {
    final parts = performer.name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.primaryGradient),
      child: Text(
        _initials,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: size * 0.36),
      ),
    );

    final url = performer.imageUrl;
    if (url == null) return fallback;
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

/// Bottom sheet with who the performer is: photo, name, role and description.
Future<void> showPerformerSheet(BuildContext context, Performer performer) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) {
      final loc = LocalizationService.instance;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, scrollController) => ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.of(sheetContext).viewPadding.bottom),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.cardBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Center(child: PerformerAvatar(performer: performer, size: 96)),
            const SizedBox(height: 14),
            Text(
              performer.name,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (performer.role != null) ...[
              const SizedBox(height: 6),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    performer.role!,
                    style: TextStyle(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                performer.description ?? loc.tr('performer_no_description'),
                style: TextStyle(
                  color: performer.description != null ? AppColors.textPrimary : AppColors.textMuted,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
