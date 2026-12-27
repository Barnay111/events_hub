import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Event picture for a banner of fixed height.
///
/// Posters are usually portrait (2:3), banners are wide: the whole poster is shown in the
/// middle over a blurred, darkened copy of itself, so nothing is cropped. Without a picture
/// (or if it fails to load) a calm gradient with an icon is shown instead of a stock photo.
class EventPoster extends StatelessWidget {
  final String imageUrl;
  final double height;

  const EventPoster({super.key, required this.imageUrl, required this.height});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    if (url.isEmpty) return _placeholder();
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              ),
            ),
          ),
          ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
          Image.network(
            url,
            fit: BoxFit.contain,
            semanticLabel: 'Постер',
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.55),
              AppColors.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          Icons.event_outlined,
          color: Colors.white.withValues(alpha: 0.5),
          size: 48,
        ),
      );
}

/// Small portrait poster for list cards; nothing when the event has no picture.
class EventPosterThumb extends StatelessWidget {
  final String imageUrl;
  final double width;

  const EventPosterThumb({super.key, required this.imageUrl, this.width = 64});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl.trim();
    if (url.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        width: width,
        height: width * 1.4,
        fit: BoxFit.cover,
        semanticLabel: 'Постер',
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: width * 1.4,
          color: AppColors.surface,
        ),
      ),
    );
  }
}
