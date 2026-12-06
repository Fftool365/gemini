import 'package:flutter/material.dart';
import '../data.dart';
import '../glass.dart';
import '../player.dart';
import '../theme.dart';
import '../ui.dart';

const ScrollPhysics _physics = AlwaysScrollableScrollPhysics(
  parent: BouncingScrollPhysics(),
);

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
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white70,
              ),
            ),
          );
        }

        if (!controller.hasPermission) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: GlassPanel(
                radius: 30,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.folder_off_rounded,
                      size: 52,
                      color: Colors.white70,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Нет доступа к\u00A0аудиофайлам',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppleMusicTheme.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Разрешите доступ к\u00A0музыке и\u00A0аудио, чтобы загрузить медиатеку.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 14.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Pressable(
                      onTap: controller.loadLibrary,
                      semanticLabel: 'Выдать доступ',
                      child: Container(
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppleMusicTheme.accent,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Text(
                          'Выдать доступ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final tracks = controller.allTracks;

        return RefreshIndicator(
          color: AppleMusicTheme.accent,
          backgroundColor: AppleMusicTheme.cardSurface,
          edgeOffset: MediaQuery.paddingOf(context).top,
          onRefresh: controller.loadLibrary,
          child: CustomScrollView(
            physics: _physics,
            slivers: [
              SliverToBoxAdapter(
                child: LargeTitle(
                  title: 'Песни',
                  subtitle: pluralRu(tracks.length, 'песня', 'песни', 'песен'),
                ),
              ),
              if (tracks.isNotEmpty)
                SliverToBoxAdapter(
                  child: AppleActionButtons(
                    onPlayAll: () => controller.playAll(tracks, shuffle: false),
                    onShuffleAll: () => controller.playAll(tracks, shuffle: true),
                  ),
                ),
              if (tracks.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.music_off_rounded,
                    title: 'На\u00A0устройстве пока нет треков',
                  ),
                )
              else
                SliverList.separated(
                  itemCount: tracks.length,
                  separatorBuilder: (_, __) => const TrackDivider(),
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
              SliverToBoxAdapter(
                child: SizedBox(height: listBottomPadding(context)),
              ),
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
          physics: _physics,
          slivers: [
            SliverToBoxAdapter(
              child: LargeTitle(
                title: 'Избранное',
                subtitle: favs.isEmpty
                    ? null
                    : pluralRu(favs.length, 'трек', 'трека', 'треков'),
              ),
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
                child: EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: 'Нет любимых треков',
                  message: 'Нажмите на\u00A0сердечко у\u00A0трека, и\u00A0он\u00A0появится здесь.',
                ),
              )
            else
              SliverList.separated(
                itemCount: favs.length,
                separatorBuilder: (_, __) => const TrackDivider(),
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
            SliverToBoxAdapter(
              child: SizedBox(height: listBottomPadding(context)),
            ),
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
          physics: _physics,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            const SliverToBoxAdapter(child: LargeTitle(title: 'Поиск')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: GlassPanel(
                  radius: 20,
                  blur: 22,
                  shadow: false,
                  child: TextField(
                    controller: _textController,
                    onChanged: widget.controller.setSearchQuery,
                    cursorColor: AppleMusicTheme.accent,
                    style: const TextStyle(
                      color: AppleMusicTheme.textPrimary,
                      fontSize: 16.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Треки, артисты, альбомы',
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      suffixIcon: _textController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Очистить',
                              icon: Icon(
                                Icons.cancel_rounded,
                                color: Colors.white.withValues(alpha: 0.6),
                                size: 20,
                              ),
                              onPressed: () {
                                _textController.clear();
                                widget.controller.setSearchQuery('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),
            ),
            if (results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Ничего не\u00A0найдено',
                ),
              )
            else
              SliverList.separated(
                itemCount: results.length,
                separatorBuilder: (_, __) => const TrackDivider(),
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
            SliverToBoxAdapter(
              child: SizedBox(height: listBottomPadding(context)),
            ),
          ],
        );
      },
    );
  }
}
