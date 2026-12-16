// lib/core/utils/audio_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioServiceProvider = Provider((ref) => AudioService());

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Reproduce un sonido corto de alerta tipo "ping/bell" para la cocina
  Future<void> playKitchenAlert() async {
    try {
      // Source.asset busca directamente en tu carpeta de assets configurada
      await _audioPlayer.play(AssetSource('sounds/alert.mp3'));
    } catch (e) {
      // Evita que un fallo de audio rompa la ejecución de la app en la cocina
      debugPrint('Error al reproducir el sonido: $e');
    }
  }
}
