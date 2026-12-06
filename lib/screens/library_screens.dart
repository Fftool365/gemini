import 'package:flutter/material.dart';
import '../data.dart';
import '../player.dart';
import '../theme.dart';
import '../ui.dart';

class LibraryScreen extends StatelessWidget {
  final PlayerController controller;

  const LibraryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppleMusicTheme.accent),
          );
        }

        if (!controller.hasPermission) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.folder_off_rounded,
                    size: 56,
                    color: AppleMusicTheme.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Нет доступа к аудиофайлам',
                    style: TextStyle(
                      color: AppleMusicTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Разрешите доступ к музыке и аудио, чтобы загрузить медиатеку.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppleMusicTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppleMusicTheme.accent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: controller.loadLibrary,
                    child: const Text('Выдать доступ'),
                  ),
                ],
              ),
            ),
          );
        }

        final tracks = controller.allTracks;

        return RefreshIndicator(
          color: AppleMusicTheme.accent,
          backgroundColor: AppleMusicTheme.elevatedSurface,
          onRefresh: controller.loadLibrary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                title: const Text('Песни'),
                floating: true,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: Text(
                        '${tracks.length}',
                        style: const TextStyle(
                          color: AppleMusicTheme.textSecondary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: AppleActionButtons(
                  onPlayAll: () => controller.playAll(tracks, shuffle: false),
                  onShuffleAll: () => controller.playAll(tracks, shuffle: true),
                ),
              ),
              if (tracks.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'На устройстве пока нет треков',
                      style: TextStyle(
                        color: AppleMusicTheme.textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                )
              else
                SliverList.separated(
                  itemCount: tracks.length,
                  separatorBuilder: (_, __) => const Padding(
                    padding: EdgeInsets.only(left: 78),
                    child: Divider(),
                  ),
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final isActive = controller.currentTrack?.id == track.id;
                    return TrackListTile(
                      track: track,
                      isActive: isActive,
                      isPlaying: controller.isPlaying,
                      isFavorite: controller.isFavorite(track.id),
                      onTap: () => controller.playFromList(tracks, index),
                      onFavoriteTap: () => controller.toggleFavorite(track.id),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 140)),
            ],
          ),
        );
      },
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  final PlayerController controller;

  const FavoritesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final favs = controller.favoriteTracks;
        return CustomScrollView(
          slivers: [
            const SliverAppBar(
              title: Text('Избранное'),
              floating: true,
            ),
            if (favs.isNotEmpty)
              SliverToBoxAdapter(
                child: AppleActionButtons(
                  onPlayAll: () => controller.playAll(favs, shuffle: false),
                  onShuffleAll: () => controller.playAll(favs, shuffle: true),
                ),
              ),
            if (favs.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 48,
                        color: AppleMusicTheme.textTertiary,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Нет любимых треков',
                        style: TextStyle(
                          color: AppleMusicTheme.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: favs.length,
                separatorBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(left: 78),
                  child: Divider(),
                ),
                itemBuilder: (context, index) {
                  final track = favs[index];
                  final isActive = controller.currentTrack?.id == track.id;
                  return TrackListTile(
                    track: track,
                    isActive: isActive,
                    isPlaying: controller.isPlaying,
                    isFavorite: true,
                    onTap: () => controller.playFromList(favs, index),
                    onFavoriteTap: () => controller.toggleFavorite(track.id),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 140)),
          ],
        );
      },
    );
  }
}

class SearchScreen extends StatefulWidget {
  final PlayerController controller;

  const SearchScreen({super.key, required this.controller});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final List<TrackItem> results = widget.controller.filteredTracks;
        return CustomScrollView(
          slivers: [
            const SliverAppBar(
              title: Text('Поиск'),
              floating: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                child: TextField(
                  controller: _textController,
                  onChanged: widget.controller.setSearchQuery,
                  style: const TextStyle(color: AppleMusicTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Треки, артисты, альбомы',
                    hintStyle: const TextStyle(
                      color: AppleMusicTheme.textSecondary,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppleMusicTheme.textSecondary,
                    ),
                    suffixIcon: _textController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.cancel_rounded,
                              color: AppleMusicTheme.textSecondary,
                              size: 20,
                            ),
                            onPressed: () {
                              _textController.clear();
                              widget.controller.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppleMusicTheme.elevatedSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            if (results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    'Ничего не найдено',
                    style: TextStyle(
                      color: AppleMusicTheme.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            else
              SliverList.separated(
                itemCount: results.length,
                separatorBuilder: (_, __) => const Padding(
                  padding: EdgeInsets.only(left: 78),
                  child: Divider(),
                ),
                itemBuilder: (context, index) {
                  final track = results[index];
                  final isActive =
                      widget.controller.currentTrack?.id == track.id;
                  return TrackListTile(
                    track: track,
                    isActive: isActive,
                    isPlaying: widget.controller.isPlaying,
                    isFavorite: widget.controller.isFavorite(track.id),
                    onTap: () => widget.controller.playFromList(results, index),
                    onFavoriteTap: () =>
                        widget.controller.toggleFavorite(track.id),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 140)),
          ],
        );
      },
    );
  }
}
