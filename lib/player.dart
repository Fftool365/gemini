import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'media.dart';

enum RepeatModeState { off, all, one }

class PlayerController extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<TrackItem> allTracks = [];
  List<TrackItem> queue = [];
  List<TrackItem> _sourceList = [];
  bool _handlingCompleted = false;
  Set<int> favoriteIds = {};
  int? currentIndex;

  bool isLoading = true;
  bool hasPermission = true;
  bool isPlaying = false;
  bool isShuffle = false;
  RepeatModeState repeatMode = RepeatModeState.off;

  Duration position = Duration.zero;
  final ValueNotifier<Duration> positionNotifier = ValueNotifier(Duration.zero);
  Duration totalDuration = Duration.zero;
  String searchQuery = '';

  TrackItem? get currentTrack {
    if (currentIndex == null ||
        currentIndex! < 0 ||
        currentIndex! >= queue.length) {
      return null;
    }
    return queue[currentIndex!];
  }

  List<TrackItem> get favoriteTracks =>
      allTracks.where((t) => favoriteIds.contains(t.id)).toList();

  List<TrackItem> get filteredTracks {
    if (searchQuery.trim().isEmpty) return allTracks;
    final q = searchQuery.toLowerCase().trim();
    return allTracks.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.artist.toLowerCase().contains(q) ||
          t.album.toLowerCase().contains(q);
    }).toList();
  }

  PlayerController() {
    _initListeners();
  }

  void _initListeners() {
    _audioPlayer.playerStateStream.listen((state) {
      isPlaying = state.playing;
      if (state.processingState == ProcessingState.completed) {
        if (!_handlingCompleted) {
          _handlingCompleted = true;
          _handleTrackCompleted().whenComplete(() => _handlingCompleted = false);
        }
      } else {
        notifyListeners();
      }
    });

    _audioPlayer.positionStream.listen((pos) {
      position = pos;
      positionNotifier.value = pos;
    });

    _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        totalDuration = dur;
        notifyListeners();
      }
    });
  }

  Future<void> init() async {
    await _loadFavorites();
    await loadLibrary();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('favorite_track_ids') ?? [];
    favoriteIds = saved.map((e) => int.tryParse(e) ?? -1).where((e) => e >= 0).toSet();
  }

  Future<void> toggleFavorite(int trackId) async {
    if (favoriteIds.contains(trackId)) {
      favoriteIds.remove(trackId);
    } else {
      favoriteIds.add(trackId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'favorite_track_ids',
      favoriteIds.map((e) => e.toString()).toList(),
    );
  }

  bool isFavorite(int trackId) => favoriteIds.contains(trackId);

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Future<void> loadLibrary() async {
    isLoading = true;
    notifyListeners();

    try {
      bool granted = await MediaLibrary.hasPermission();
      if (!granted) {
        granted = await MediaLibrary.requestPermission();
      }
      hasPermission = granted;

      if (!granted) {
        allTracks = [];
        queue = [];
        isLoading = false;
        notifyListeners();
        return;
      }

      final songs = await MediaLibrary.querySongs();
      songs.sort((a, b) => ((a['title'] as String?) ?? (a['displayName'] as String?) ?? '')
          .toLowerCase()
          .compareTo(((b['title'] as String?) ?? (b['displayName'] as String?) ?? '').toLowerCase()));

      allTracks = [
        for (int i = 0; i < songs.length; i++)
          if (((songs[i]['uri'] as String?) ?? '').isNotEmpty)
            TrackFormatter.fromMap(songs[i], i),
      ];
      queue = List.of(allTracks);
      _sourceList = List.of(allTracks);
    } catch (_) {
      allTracks = [];
      queue = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> playFromList(List<TrackItem> sourceList, int index) async {
    if (index < 0 || index >= sourceList.length) return;
    _sourceList = List.of(sourceList);
    queue = List.of(sourceList);
    if (isShuffle) {
      final active = queue[index];
      final rest = queue.where((t) => t.id != active.id).toList()..shuffle(Random());
      queue = [active, ...rest];
      index = 0;
    }
    await _playQueueIndex(index);
  }

  Future<void> _playQueueIndex(int index) async {
    if (index < 0 || index >= queue.length) return;
    currentIndex = index;
    final track = queue[index];
    totalDuration = track.duration;
    position = Duration.zero;
    positionNotifier.value = Duration.zero;
    notifyListeners();

    try {
      await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(track.uri)));
      await _audioPlayer.play();
    } catch (_) {
      notifyListeners();
    }
  }

  Future<void> playAll(List<TrackItem> sourceList, {bool shuffle = false}) async {
    if (sourceList.isEmpty) return;
    isShuffle = shuffle;
    _sourceList = List.of(sourceList);
    queue = List.of(sourceList);
    if (shuffle) {
      queue.shuffle(Random());
    }
    await _playQueueIndex(0);
  }

  void toggleShuffle() {
    isShuffle = !isShuffle;
    if (currentTrack != null && queue.isNotEmpty) {
      final active = currentTrack!;
      if (isShuffle) {
        final rest = queue.where((t) => t.id != active.id).toList()..shuffle(Random());
        queue = [active, ...rest];
        currentIndex = 0;
      } else {
        queue = List.of(_sourceList.isEmpty ? allTracks : _sourceList);
        final idx = queue.indexWhere((t) => t.id == active.id);
        currentIndex = idx >= 0 ? idx : 0;
      }
    }
    notifyListeners();
  }

  void cycleRepeatMode() {
    switch (repeatMode) {
      case RepeatModeState.off:
        repeatMode = RepeatModeState.all;
        break;
      case RepeatModeState.all:
        repeatMode = RepeatModeState.one;
        break;
      case RepeatModeState.one:
        repeatMode = RepeatModeState.off;
        break;
    }
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (currentTrack == null) {
      await playAll(allTracks);
      return;
    }
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _handleTrackCompleted() async {
    if (repeatMode == RepeatModeState.one && currentIndex != null) {
      await _playQueueIndex(currentIndex!);
      return;
    }
    await playNext(autoAdvance: true);
  }

  Future<void> playNext({bool autoAdvance = false}) async {
    if (queue.isEmpty) return;
    final nextIdx = (currentIndex ?? -1) + 1;
    if (nextIdx >= queue.length) {
      if (repeatMode == RepeatModeState.all || !autoAdvance) {
        await _playQueueIndex(0);
      } else {
        await _audioPlayer.stop();
        position = Duration.zero;
        positionNotifier.value = Duration.zero;
        notifyListeners();
      }
      return;
    }
    await _playQueueIndex(nextIdx);
  }

  Future<void> playPrevious() async {
    if (queue.isEmpty) return;
    if (position.inSeconds > 3 && currentIndex != null) {
      await seekTo(Duration.zero);
      return;
    }
    final prevIdx = ((currentIndex ?? 0) - 1 + queue.length) % queue.length;
    await _playQueueIndex(prevIdx);
  }

  Future<void> seekTo(Duration target) async {
    await _audioPlayer.seek(target);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    positionNotifier.dispose();
    super.dispose();
  }
}
