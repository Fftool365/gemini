import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass.dart';
import 'player.dart';
import 'screens/library_screens.dart';
import 'screens/now_playing.dart';
import 'theme.dart';
import 'ui.dart';

class PlayerShell extends StatefulWidget {
  const PlayerShell({super.key});

  @override
  State<PlayerShell> createState() => _PlayerShellState();
}

class _PlayerShellState extends State<PlayerShell> {
  final PlayerController _controller = PlayerController();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openNowPlaying() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => NowPlayingSheet(controller: _controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final pages = [
      LibraryScreen(controller: _controller),
      FavoritesScreen(controller: _controller),
      SearchScreen(controller: _controller),
    ];

    return Scaffold(
      backgroundColor: AppleMusicTheme.background,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => AmbientBackground(
                colors: _controller.currentTrack?.gradient ??
                    AppleMusicTheme.idleGradient,
                intensity: _controller.currentTrack == null ? 0.7 : 0.9,
              ),
            ),
          ),
          Positioned.fill(
            child: IndexedStack(index: _tabIndex, children: pages),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: bottomInset + 10,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final track = _controller.currentTrack;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.bottomCenter,
                      child: track == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _MiniPlayer(
                                controller: _controller,
                                onTap: _openNowPlaying,
                              ),
                            ),
                    ),
                    _GlassTabBar(
                      index: _tabIndex,
                      onChanged: (i) {
                        if (i != _tabIndex) {
                          HapticFeedback.selectionClick();
                          setState(() => _tabIndex = i);
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  final PlayerController controller;
  final VoidCallback onTap;

  const _MiniPlayer({required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final track = controller.currentTrack!;
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      semanticLabel: 'Открыть плеер',
      child: GlassPanel(
        radius: 28,
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                TrackArtwork(track: track, size: 46, radius: 14, iconSize: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppleMusicTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.62),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: controller.isPlaying ? 'Пауза' : 'Играть',
                  onPressed: controller.togglePlayPause,
                  icon: Icon(
                    controller.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                IconButton(
                  tooltip: 'Следующий трек',
                  onPressed: () => controller.playNext(),
                  icon: const Icon(
                    Icons.fast_forward_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 14, 8),
              child: ValueListenableBuilder<Duration>(
                valueListenable: controller.positionNotifier,
                builder: (context, pos, _) {
                  final total = controller.totalDuration.inMilliseconds;
                  final double v = total > 0
                      ? (pos.inMilliseconds / total).clamp(0.0, 1.0).toDouble()
                      : 0.0;
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassTabBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _GlassTabBar({required this.index, required this.onChanged});

  static const _items = <_TabSpec>[
    _TabSpec(Icons.library_music_outlined, Icons.library_music_rounded, 'Медиатека'),
    _TabSpec(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Избранное'),
    _TabSpec(Icons.search_rounded, Icons.search_rounded, 'Поиск'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 34,
      padding: const EdgeInsets.all(5),
      child: SizedBox(
        height: 60,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _items.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  left: itemWidth * index,
                  top: 0,
                  bottom: 0,
                  width: itemWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 0.8,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (int i = 0; i < _items.length; i++)
                      Expanded(
                        child: Pressable(
                          onTap: () => onChanged(i),
                          scale: 0.92,
                          semanticLabel: _items[i].label,
                          child: _TabButton(
                            spec: _items[i],
                            selected: i == index,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabSpec {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _TabSpec(this.icon, this.selectedIcon, this.label);
}

class _TabButton extends StatelessWidget {
  final _TabSpec spec;
  final bool selected;

  const _TabButton({required this.spec, required this.selected});

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppleMusicTheme.accent
        : Colors.white.withValues(alpha: 0.66);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(selected ? spec.selectedIcon : spec.icon, color: color, size: 25),
        const SizedBox(height: 2),
        Text(
          spec.label,
          maxLines: 1,
          style: TextStyle(
            color: color,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}
