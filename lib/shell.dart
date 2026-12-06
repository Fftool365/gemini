import 'package:flutter/material.dart';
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NowPlayingSheet(controller: _controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      LibraryScreen(controller: _controller),
      FavoritesScreen(controller: _controller),
      SearchScreen(controller: _controller),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final track = _controller.currentTrack;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (track != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: Material(
                    color: AppleMusicTheme.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    elevation: 6,
                    child: InkWell(
                      onTap: _openNowPlaying,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            TrackArtwork(
                              track: track,
                              size: 42,
                              radius: 8,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 10),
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
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    track.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppleMusicTheme.textSecondary,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _controller.togglePlayPause,
                              icon: Icon(
                                _controller.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: AppleMusicTheme.textPrimary,
                                size: 28,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _controller.playNext(),
                              icon: const Icon(
                                Icons.fast_forward_rounded,
                                color: AppleMusicTheme.textPrimary,
                                size: 26,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Container(
                decoration: const BoxDecoration(
                  color: AppleMusicTheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: AppleMusicTheme.divider,
                      width: 0.5,
                    ),
                  ),
                ),
                child: NavigationBar(
                  height: 62,
                  backgroundColor: Colors.transparent,
                  indicatorColor: Colors.transparent,
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (idx) {
                    setState(() => _tabIndex = idx);
                  },
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(
                        Icons.library_music_outlined,
                        color: AppleMusicTheme.textSecondary,
                      ),
                      selectedIcon: Icon(
                        Icons.library_music_rounded,
                        color: AppleMusicTheme.accent,
                      ),
                      label: 'Медиатека',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.favorite_border_rounded,
                        color: AppleMusicTheme.textSecondary,
                      ),
                      selectedIcon: Icon(
                        Icons.favorite_rounded,
                        color: AppleMusicTheme.accent,
                      ),
                      label: 'Избранное',
                    ),
                    NavigationDestination(
                      icon: Icon(
                        Icons.search_rounded,
                        color: AppleMusicTheme.textSecondary,
                      ),
                      selectedIcon: Icon(
                        Icons.search_rounded,
                        color: AppleMusicTheme.accent,
                      ),
                      label: 'Поиск',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
