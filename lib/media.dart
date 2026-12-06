import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Доступ к медиатеке устройства через собственный канал (MainActivity.kt).
/// Заменяет on_audio_query, который не собирается с современным Gradle.
class MediaLibrary {
  static const MethodChannel _channel = MethodChannel('aurora/media');
  static final Map<String, Future<Uint8List?>> _artworkCache = {};

  static Future<bool> hasPermission() async =>
      (await _channel.invokeMethod<bool>('hasPermission')) ?? false;

  static Future<bool> requestPermission() async =>
      (await _channel.invokeMethod<bool>('requestPermission')) ?? false;

  static Future<List<Map<String, dynamic>>> querySongs() async {
    final raw = await _channel.invokeListMethod<Map>('querySongs') ?? const [];
    return raw.map((m) => Map<String, dynamic>.from(m)).toList();
  }

  /// Обложка трека (JPEG) или null, если её нет. Результат кешируется.
  static Future<Uint8List?> artwork(int id, {int size = 256}) {
    return _artworkCache.putIfAbsent(
      '$id:$size',
      () async {
        try {
          return await _channel.invokeMethod<Uint8List>(
            'getArtwork',
            {'id': id, 'size': size},
          );
        } catch (_) {
          return null;
        }
      },
    );
  }
}
