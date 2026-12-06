import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

class TrackItem {
  final int id;
  final String uri;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final List<Color> gradient;

  const TrackItem({
    required this.id,
    required this.uri,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.gradient,
  });

  String get formattedDuration {
    final totalSeconds = duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class TrackFormatter {
  static const List<List<Color>> _palettes = [
    [Color(0xFFFA2D48), Color(0xFF7A1429)],
    [Color(0xFF2D7CFA), Color(0xFF14357A)],
    [Color(0xFF9B4DFF), Color(0xFF3E167A)],
    [Color(0xFF2DC7FA), Color(0xFF14567A)],
    [Color(0xFFFF6B3D), Color(0xFF7A2A14)],
    [Color(0xFF34C759), Color(0xFF145926)],
  ];

  static String cleanTitle(String? rawTitle, String displayName) {
    final raw = (rawTitle != null && rawTitle.trim().isNotEmpty)
        ? rawTitle.trim()
        : displayName.replaceAll(RegExp(r'\.[^.]+$'), '').trim();

    final cleaned = raw
        .replaceFirst(RegExp(r'^\d+[\-_\s]+'), '')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty || RegExp(r'^[\d\s\-()]+$').hasMatch(cleaned)) {
      return 'Аудиозапись';
    }
    return cleaned;
  }

  static String cleanArtist(String? rawArtist) {
    if (rawArtist == null ||
        rawArtist.trim().isEmpty ||
        rawArtist.toLowerCase().contains('unknown') ||
        rawArtist == '<unknown>') {
      return 'Неизвестный артист';
    }
    return rawArtist.trim();
  }

  static String cleanAlbum(String? rawAlbum) {
    if (rawAlbum == null ||
        rawAlbum.trim().isEmpty ||
        rawAlbum.toLowerCase().contains('unknown') ||
        rawAlbum == '<unknown>') {
      return 'Сингл';
    }
    return rawAlbum.trim();
  }

  static TrackItem fromSongModel(SongModel song, int index) {
    return TrackItem(
      id: song.id,
      uri: song.uri ?? '',
      title: cleanTitle(song.title, song.displayNameWOExt),
      artist: cleanArtist(song.artist),
      album: cleanAlbum(song.album),
      duration: Duration(milliseconds: song.duration ?? 0),
      gradient: _palettes[index % _palettes.length],
    );
  }
}
