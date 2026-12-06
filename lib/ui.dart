import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'data.dart';
import 'theme.dart';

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
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: QueryArtworkWidget(
          id: track.id,
          type: ArtworkType.AUDIO,
          artworkFit: BoxFit.cover,
          artworkBorder: BorderRadius.circular(radius),
          nullArtworkWidget: _FallbackArtwork(
            gradient: track.gradient,
            iconSize: iconSize,
          ),
        ),
      ),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  final List<Color> gradient;
  final double iconSize;

  const _FallbackArtwork({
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
          color: Colors.white.withValues(alpha: 0.9),
          size: iconSize,
        ),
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
                TrackArtwork(track: track, size: 50, radius: 8),
                if (isActive)
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isPlaying
                          ? Icons.equalizer_rounded
                          : Icons.pause_rounded,
                      color: AppleMusicTheme.accent,
                      size: 22,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppleMusicTheme.textSecondary,
                      fontSize: 13.5,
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
            const SizedBox(width: 4),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: onFavoriteTap,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite
                    ? AppleMusicTheme.accent
                    : AppleMusicTheme.textTertiary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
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
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: _PillActionButton(
              icon: Icons.play_arrow_rounded,
              label: 'Слушать',
              onTap: onPlayAll,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _PillActionButton(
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

class _PillActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PillActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppleMusicTheme.elevatedSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppleMusicTheme.accent, size: 22),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppleMusicTheme.accent,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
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
