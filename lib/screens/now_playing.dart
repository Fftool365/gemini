import 'package:flutter/material.dart';
import '../player.dart';
import '../theme.dart';
import '../ui.dart';

class NowPlayingSheet extends StatelessWidget {
  final PlayerController controller;

  const NowPlayingSheet({super.key, required this.controller});

  String _format(Duration d) {
    final total = d.inSeconds;
    final mins = total ~/ 60;
    final secs = (total % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final track = controller.currentTrack;
        if (track == null) return const SizedBox.shrink();

        final maxMs = controller.totalDuration.inMilliseconds > 0
            ? controller.totalDuration.inMilliseconds.toDouble()
            : 1.0;
        final currentMs = controller.position.inMilliseconds
            .clamp(0, maxMs.toInt())
            .toDouble();
        final isFav = controller.isFavorite(track.id);

        return Container(
          decoration: const BoxDecoration(
            color: AppleMusicTheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(26, 14, 26, 36),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 30),
                AnimatedScale(
                  scale: controller.isPlaying ? 1.0 : 0.92,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.55),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: TrackArtwork(
                      track: track,
                      size: 280,
                      radius: 20,
                      iconSize: 96,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppleMusicTheme.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            track.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppleMusicTheme.textSecondary,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppleMusicTheme.elevatedSurface,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => controller.toggleFavorite(track.id),
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav
                              ? AppleMusicTheme.accent
                              : AppleMusicTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppleMusicTheme.textPrimary,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppleMusicTheme.textPrimary,
                    overlayColor: Colors.white12,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    min: 0,
                    max: maxMs,
                    value: currentMs,
                    onChanged: (value) {
                      controller.seekTo(Duration(milliseconds: value.toInt()));
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _format(controller.position),
                        style: const TextStyle(
                          color: AppleMusicTheme.textSecondary,
                          fontSize: 12,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '-${_format(controller.totalDuration - controller.position)}',
                        style: const TextStyle(
                          color: AppleMusicTheme.textSecondary,
                          fontSize: 12,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: controller.toggleShuffle,
                      icon: Icon(
                        Icons.shuffle_rounded,
                        color: controller.isShuffle
                            ? AppleMusicTheme.accent
                            : AppleMusicTheme.textSecondary,
                        size: 24,
                      ),
                    ),
                    IconButton(
                      iconSize: 42,
                      color: AppleMusicTheme.textPrimary,
                      onPressed: controller.playPrevious,
                      icon: const Icon(Icons.fast_rewind_rounded),
                    ),
                    GestureDetector(
                      onTap: controller.togglePlayPause,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: AppleMusicTheme.textPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          controller.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.black,
                          size: 42,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 42,
                      color: AppleMusicTheme.textPrimary,
                      onPressed: () => controller.playNext(),
                      icon: const Icon(Icons.fast_forward_rounded),
                    ),
                    IconButton(
                      onPressed: controller.cycleRepeatMode,
                      icon: Icon(
                        controller.repeatMode == RepeatModeState.one
                            ? Icons.repeat_one_rounded
                            : Icons.repeat_rounded,
                        color: controller.repeatMode != RepeatModeState.off
                            ? AppleMusicTheme.accent
                            : AppleMusicTheme.textSecondary,
                        size: 24,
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
}
