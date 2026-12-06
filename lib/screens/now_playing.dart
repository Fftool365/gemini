import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../glass.dart';
import '../player.dart';
import '../theme.dart';
import '../ui.dart';

class NowPlayingSheet extends StatefulWidget {
  final PlayerController controller;

  const NowPlayingSheet({super.key, required this.controller});

  @override
  State<NowPlayingSheet> createState() => _NowPlayingSheetState();
}

class _NowPlayingSheetState extends State<NowPlayingSheet> {
  double? _dragValue;

  PlayerController get c => widget.controller;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final track = c.currentTrack;
        if (track == null) return const SizedBox.shrink();
        final isFav = c.isFavorite(track.id);

        return SizedBox(
          height: media.size.height - media.padding.top - 8,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            child: Stack(
              children: [
                Positioned.fill(
                  child: AmbientBackground(colors: track.gradient, intensity: 1.15),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    28,
                    12,
                    28,
                    math.max(media.padding.bottom, 12) + 20,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final art = math.min(
                              box.maxWidth,
                              math.max(box.maxHeight - 40, 140.0),
                            );
                            return Center(
                              child: AnimatedScale(
                                scale: c.isPlaying ? 1.0 : 0.9,
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutBack,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(26),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.5),
                                        blurRadius: 40,
                                        offset: const Offset(0, 22),
                                      ),
                                    ],
                                  ),
                                  child: TrackArtwork(
                                    track: track,
                                    size: art,
                                    radius: 26,
                                    iconSize: art * 0.3,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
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
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  track.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.66),
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          GlassCircleButton(
                            icon: isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? AppleMusicTheme.accent : Colors.white,
                            size: 46,
                            iconSize: 22,
                            shadow: false,
                            semanticLabel: isFav
                                ? 'Убрать из\u00A0избранного'
                                : 'Добавить в\u00A0избранное',
                            onTap: () {
                              HapticFeedback.selectionClick();
                              c.toggleFavorite(track.id);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _buildProgress(context),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GlassCircleButton(
                            icon: Icons.shuffle_rounded,
                            size: 50,
                            iconSize: 22,
                            shadow: false,
                            color: c.isShuffle
                                ? AppleMusicTheme.accent
                                : Colors.white.withValues(alpha: 0.85),
                            semanticLabel: 'Перемешать',
                            onTap: c.toggleShuffle,
                          ),
                          GlassCircleButton(
                            icon: Icons.fast_rewind_rounded,
                            size: 60,
                            iconSize: 32,
                            semanticLabel: 'Предыдущий трек',
                            onTap: () => c.playPrevious(),
                          ),
                          GlassCircleButton(
                            icon: c.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 82,
                            iconSize: 46,
                            semanticLabel: c.isPlaying ? 'Пауза' : 'Играть',
                            onTap: () {
                              HapticFeedback.lightImpact();
                              c.togglePlayPause();
                            },
                          ),
                          GlassCircleButton(
                            icon: Icons.fast_forward_rounded,
                            size: 60,
                            iconSize: 32,
                            semanticLabel: 'Следующий трек',
                            onTap: () => c.playNext(),
                          ),
                          GlassCircleButton(
                            icon: c.repeatMode == RepeatModeState.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            size: 50,
                            iconSize: 22,
                            shadow: false,
                            color: c.repeatMode != RepeatModeState.off
                                ? AppleMusicTheme.accent
                                : Colors.white.withValues(alpha: 0.85),
                            semanticLabel: 'Повтор',
                            onTap: c.cycleRepeatMode,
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
      },
    );
  }

  Widget _buildProgress(BuildContext context) {
    return ValueListenableBuilder<Duration>(
      valueListenable: c.positionNotifier,
      builder: (context, pos, _) {
        final totalMs = math.max(c.totalDuration.inMilliseconds, 1).toDouble();
        final double posMs = pos.inMilliseconds.toDouble().clamp(0.0, totalMs).toDouble();
        final double value = _dragValue ?? posMs;
        final shownPos = Duration(milliseconds: value.round());
        final remaining = Duration(
          milliseconds: math.max((totalMs - value).round(), 0),
        );
        final dragging = _dragValue != null;

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: dragging ? 10 : 6,
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.24),
                thumbColor: Colors.white,
                overlayColor: Colors.transparent,
                trackShape: const RoundedRectSliderTrackShape(),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 0,
                  elevation: 0,
                  pressedElevation: 0,
                ),
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                min: 0,
                max: totalMs,
                value: value.clamp(0.0, totalMs).toDouble(),
                onChangeStart: (v) => setState(() => _dragValue = v),
                onChanged: (v) => setState(() => _dragValue = v),
                onChangeEnd: (v) {
                  c.seekTo(Duration(milliseconds: v.round()));
                  setState(() => _dragValue = null);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(shownPos),
                    style: _timeStyle,
                  ),
                  Text(
                    '\u2212${formatDuration(remaining)}',
                    style: _timeStyle,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static final TextStyle _timeStyle = TextStyle(
    color: Colors.white.withValues(alpha: 0.6),
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
