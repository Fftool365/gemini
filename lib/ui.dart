import 'dart:typed_data';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';
import 'glass.dart';
import 'media.dart';
import 'theme.dart';

/// Отступ под плавающей нижней панелью (мини-плеер + таб-бар).
double listBottomPadding(BuildContext context) =>
    210 + MediaQuery.paddingOf(context).bottom;

class TrackArtwork extends StatelessWidget {
  final TrackItem track;
  final double size;
  final double radius;
  final double iconSize;

  const TrackArtwork({
    super.key,
    required this.track,
    this.size = 50,
    this.radius = 8,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: FutureBuilder<Uint8List?>(
          future: MediaLibrary.artwork(track.id, size: size > 120 ? 640 : 256),
          builder: (context, snapshot) {
            final bytes = snapshot.data;
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: bytes != null
                  ? Image.memory(
                      bytes,
                      key: ValueKey('art-${track.id}'),
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      cacheWidth: (size * dpr).round(),
                    )
                  : _FallbackArtwork(
                      key: ValueKey('fallback-${track.id}'),
                      gradient: track.gradient,
                      iconSize: iconSize,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  final List<Color> gradient;
  final double iconSize;

  const _FallbackArtwork({
    super.key,
    required this.gradient,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: Colors.white.withValues(alpha: 0.92),
          size: iconSize,
        ),
      ),
    );
  }
}

/// Большой заголовок экрана в стиле iOS.
class LargeTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const LargeTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, top + 18, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppleMusicTheme.largeTitle),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppleMusicTheme.textSecondary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TrackListTile extends StatelessWidget {
  final TrackItem track;
  final bool isActive;
  final bool isPlaying;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const TrackListTile({
    super.key,
    required this.track,
    required this.isActive,
    required this.isPlaying,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                TrackArtwork(track: track, size: 52, radius: 10),
                if (isActive)
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.48),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isPlaying ? Icons.equalizer_rounded : Icons.pause_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isActive
                          ? AppleMusicTheme.accent
                          : AppleMusicTheme.textPrimary,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppleMusicTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              track.formattedDuration,
              style: const TextStyle(
                color: AppleMusicTheme.textTertiary,
                fontSize: 13,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            IconButton(
              tooltip: isFavorite ? 'Убрать из избранного' : 'В\u00A0избранное',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                HapticFeedback.selectionClick();
                onFavoriteTap();
              },
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite
                    ? AppleMusicTheme.accent
                    : AppleMusicTheme.textTertiary,
                size: 21,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TrackDivider extends StatelessWidget {
  const TrackDivider({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(left: 82, right: 16),
        child: Divider(),
      );
}

class AppleActionButtons extends StatelessWidget {
  final VoidCallback onPlayAll;
  final VoidCallback onShuffleAll;

  const AppleActionButtons({
    super.key,
    required this.onPlayAll,
    required this.onShuffleAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: _GlassPillButton(
              icon: Icons.play_arrow_rounded,
              label: 'Слушать',
              onTap: onPlayAll,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _GlassPillButton(
              icon: Icons.shuffle_rounded,
              label: 'Перемешать',
              onTap: onShuffleAll,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _GlassPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      semanticLabel: label,
      child: GlassPanel(
        radius: 18,
        blur: 22,
        shadow: false,
        child: SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppleMusicTheme.accent, size: 24),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppleMusicTheme.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;

  const EmptyState({super.key, required this.icon, required this.title, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(32, 0, 32, listBottomPadding(context) / 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppleMusicTheme.textTertiary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppleMusicTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppleMusicTheme.textSecondary,
                  fontSize: 14.5,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
