import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';

/// Audio priority levels
enum AudioPriority { low, medium, high, critical }

/// Sound effects
enum SoundEffect {
  countdown,
  sprintStart,
  rivalCaught,
  newRecord,
  sprintEnd,
  allCaught,
  warning,
}

/// Audio Service for TTS and sound effects
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;
  final List<_QueuedMessage> _messageQueue = [];

  /// Initialize the audio service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Configure TTS
    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.55); // Slightly faster
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    // Set completion handler
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      _processQueue();
    });

    _tts.setErrorHandler((message) {
      _isSpeaking = false;
      _processQueue();
    });

    _isInitialized = true;
  }

  /// Speak a message with priority
  Future<void> speak(String message, {AudioPriority priority = AudioPriority.medium}) async {
    if (!_isInitialized) await initialize();

    final queuedMessage = _QueuedMessage(message, priority);

    // Critical messages interrupt everything
    if (priority == AudioPriority.critical) {
      await _tts.stop();
      _isSpeaking = false;
      _messageQueue.clear();
      await _speakNow(message);
      return;
    }

    // High priority goes to front of queue
    if (priority == AudioPriority.high) {
      _messageQueue.insert(0, queuedMessage);
    } else {
      _messageQueue.add(queuedMessage);
    }

    _processQueue();
  }

  /// Process the message queue
  void _processQueue() {
    if (_isSpeaking || _messageQueue.isEmpty) return;

    final message = _messageQueue.removeAt(0);
    _speakNow(message.text);
  }

  /// Speak immediately
  Future<void> _speakNow(String message) async {
    _isSpeaking = true;
    await _tts.speak(message);
  }

  /// Stop speaking
  Future<void> stop() async {
    await _tts.stop();
    _isSpeaking = false;
    _messageQueue.clear();
  }

  /// Play countdown
  Future<void> playCountdown(int number) async {
    await speak('$number', priority: AudioPriority.critical);
  }

  /// Announce sprint start
  Future<void> announceSprintStart(int numTargets) async {
    await speak(
      'CAZA INICIADA! $numTargets objetivos. ALCANZALOS!',
      priority: AudioPriority.critical,
    );
  }

  /// Announce speed update
  Future<void> announceSpeed(double speedKmh) async {
    await speak(
      '${speedKmh.toStringAsFixed(1)} kilometros hora',
      priority: AudioPriority.low,
    );
  }

  /// Announce rival proximity
  Future<void> announceRivalProximity(String rivalName, double distanceM) async {
    final distance = distanceM.toStringAsFixed(0);
    if (distanceM < 3) {
      await speak('AHORA! CAZALO!', priority: AudioPriority.critical);
    } else if (distanceM < 5) {
      await speak('$rivalName a $distance metros! ACELERA!', priority: AudioPriority.high);
    } else if (distanceM < 10) {
      await speak('$rivalName a $distance metros!', priority: AudioPriority.medium);
    }
  }

  /// Announce rival caught
  Future<void> announceRivalCaught(String rivalName, int caught, int total) async {
    await speak(
      '$rivalName ALCANZADO! $caught de $total!',
      priority: AudioPriority.critical,
    );
  }

  /// Announce all rivals caught
  Future<void> announceAllCaught() async {
    await speak(
      'TODOS ALCANZADOS! INCREIBLE!',
      priority: AudioPriority.critical,
    );
  }

  /// Announce time warning
  Future<void> announceTimeWarning(int seconds) async {
    await speak('$seconds SEGUNDOS!', priority: AudioPriority.high);
  }

  /// Announce half time
  Future<void> announceHalfTime(int caught) async {
    await speak(
      'MITAD DEL SPRINT! $caught eliminados!',
      priority: AudioPriority.medium,
    );
  }

  /// Announce sprint end
  Future<void> announceSprintEnd(int caught, int total) async {
    String message;
    if (caught == total) {
      message = 'PERFECTO! Todos alcanzados!';
    } else if (caught >= total - 1) {
      message = 'EXCELENTE! $caught de $total alcanzados!';
    } else if (caught > 0) {
      message = '$caught de $total alcanzados. Puedes mas!';
    } else {
      message = 'Sprint terminado. Sigue intentando!';
    }
    await speak(message, priority: AudioPriority.critical);
  }

  /// Announce rest period
  Future<void> announceRest(int restDuration) async {
    await speak('Recupera. $restDuration segundos.', priority: AudioPriority.medium);
  }

  /// Announce new personal record
  Future<void> announceNewRecord(double speedKmh) async {
    await speak(
      'NUEVO RECORD! ${speedKmh.toStringAsFixed(1)} kilometros hora!',
      priority: AudioPriority.critical,
    );
  }

  /// Announce workout complete
  Future<void> announceWorkoutComplete(int totalCaught, int totalPossible) async {
    final percentage = (totalCaught / totalPossible * 100).toStringAsFixed(0);
    await speak(
      'Entrenamiento completado! $percentage por ciento de objetivos alcanzados!',
      priority: AudioPriority.critical,
    );
  }

  /// Dispose resources
  void dispose() {
    _tts.stop();
    _messageQueue.clear();
  }
}

/// Internal class for queued messages
class _QueuedMessage {
  final String text;
  final AudioPriority priority;

  _QueuedMessage(this.text, this.priority);
}
