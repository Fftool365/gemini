import 'package:flutter/material.dart';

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

  String get formattedDuration => formatDuration(duration);
}

String formatDuration(Duration d) {
  final total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final minutes = total ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// «12 песен», «1 песня», «3 песни».
String pluralRu(int n, String one, String few, String many) {
  final mod100 = n % 100;
  final mod10 = n % 10;
  if (mod100 >= 11 && mod100 <= 14) return '$n\u00A0$many';
  if (mod10 == 1) return '$n\u00A0$one';
  if (mod10 >= 2 && mod10 <= 4) return '$n\u00A0$few';
  return '$n\u00A0$many';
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

  static bool _isUnknown(String? v) =>
      v == null ||
      v.trim().isEmpty ||
      v.trim() == '<unknown>' ||
      v.toLowerCase().contains('unknown');

  static String cleanTitle(String? rawTitle, String? displayName) {
    final fallback =
        (displayName ?? '').replaceAll(RegExp(r'\.[^.]+$'), '').trim();
    final raw = (rawTitle != null && rawTitle.trim().isNotEmpty)
        ? rawTitle.trim()
        : fallback;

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

  static String cleanArtist(String? raw) =>
      _isUnknown(raw) ? 'Неизвестный артист' : raw!.trim();

  static String cleanAlbum(String? raw) =>
      _isUnknown(raw) ? 'Сингл' : raw!.trim();

  static TrackItem fromMap(Map<String, dynamic> m, int index) {
    return TrackItem(
      id: (m['id'] as num).toInt(),
      uri: (m['uri'] as String?) ?? '',
      title: cleanTitle(m['title'] as String?, m['displayName'] as String?),
      artist: cleanArtist(m['artist'] as String?),
      album: cleanAlbum(m['album'] as String?),
      duration: Duration(milliseconds: ((m['duration'] as num?) ?? 0).toInt()),
      gradient: _palettes[index % _palettes.length],
    );
  }

  static List<Color> paletteAt(int index) => _palettes[index % _palettes.length];
}
