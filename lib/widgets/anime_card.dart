import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/models.dart';

class MediaPosterCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String badge;
  final double? score;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  const MediaPosterCard({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.badge,
    this.score,
    this.fallbackIcon = Icons.play_circle_fill_rounded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x14FFFFFF)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _PlaceholderCover(title: title, icon: fallbackIcon),
                    )
                  : _PlaceholderCover(title: title, icon: fallbackIcon),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(badge, style: const TextStyle(fontSize: 11, color: AppColors.cyan)),
                      if (score != null)
                        Text(
                          '★ ${score!.toStringAsFixed(1)}',
                          style: const TextStyle(fontSize: 11, color: Colors.amber),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderCover extends StatelessWidget {
  final String title;
  final IconData icon;
  const _PlaceholderCover({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4C1D95), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Colors.white70),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimeGridSection extends StatelessWidget {
  final String title;
  final List<AnimeItem> items;
  final ValueChanged<AnimeItem> onTap;

  const AnimeGridSection({
    super.key,
    required this.title,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (_, i) {
            final a = items[i];
            return MediaPosterCard(
              title: a.title,
              imageUrl: a.imageUrl,
              badge: a.isOpenLicense ? 'FREE HD' : a.type,
              score: a.score,
              onTap: () => onTap(a),
            );
          },
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
