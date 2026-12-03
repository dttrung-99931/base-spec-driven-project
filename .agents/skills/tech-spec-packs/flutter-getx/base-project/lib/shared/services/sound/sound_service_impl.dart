import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service.dart';
import 'package:flutter_getx_base/shared/services/sound/wav_file_cache.dart'
    if (dart.library.html) 'package:flutter_getx_base/shared/services/sound/wav_file_cache_web.dart';

class SoundServiceImpl implements SoundService {
  SoundServiceImpl({bool? useAssetSource})
      : _useAssetSource = useAssetSource ?? kIsWeb;

  AudioPlayer _player = AudioPlayer();
  final bool _useAssetSource;
  var _configured = false;
  var _playGate = Future<void>.value();
  final _cachedFiles = <String, String>{};

  static const _assetBySound = {
    PlannerSound.start: 'sounds/task_start.wav',
    PlannerSound.complete: 'sounds/task_complete.wav',
    PlannerSound.pause: 'sounds/task_pause.wav',
  };

  @override
  Future<void> notify(PlannerSound sound, SoundMode mode) async {
    switch (mode) {
      case SoundMode.silent:
        return;
      case SoundMode.vibrate:
        await _vibrate(sound);
      case SoundMode.sound:
        // Serialize plays so a stuck prepare cannot pile up timeouts.
        final previous = _playGate;
        final done = Completer<void>();
        _playGate = done.future;
        try {
          await previous.catchError((_) {});
          await _play(sound);
        } finally {
          if (!done.isCompleted) done.complete();
        }
    }
  }

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    try {
      // USAGE_MEDIA is the most reliable Android path for short WAV chimes.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setVolume(1);
    } catch (error, stack) {
      if (kDebugMode) {
        debugPrint('SoundService configure failed: $error\n$stack');
      }
    } finally {
      _configured = true;
    }
  }

  Future<void> _vibrate(PlannerSound sound) async {
    try {
      switch (sound) {
        case PlannerSound.start:
          await HapticFeedback.mediumImpact();
        case PlannerSound.complete:
          await HapticFeedback.heavyImpact();
          await Future<void>.delayed(const Duration(milliseconds: 80));
          await HapticFeedback.heavyImpact();
        case PlannerSound.pause:
          await HapticFeedback.lightImpact();
      }
    } catch (_) {
      // Haptics are optional; unsupported devices should not block actions.
    }
  }

  Future<void> _play(PlannerSound sound) async {
    await _ensureConfigured();
    final asset = _assetBySound[sound];
    if (asset == null) return;
    try {
      try {
        await _player.stop();
      } catch (_) {}
      if (_useAssetSource) {
        await _player
            .play(AssetSource(asset), volume: 1)
            .timeout(const Duration(seconds: 3));
        return;
      }
      // Device file + short timeout: AssetSource prepare often hangs on Android.
      final path = await cacheWavAssetAsFile(asset, cache: _cachedFiles);
      await _player
          .play(
            DeviceFileSource(path, mimeType: 'audio/wav'),
            mode: PlayerMode.mediaPlayer,
            volume: 1,
          )
          .timeout(const Duration(seconds: 3));
    } catch (error, stack) {
      if (kDebugMode) {
        debugPrint('SoundService play failed ($asset): $error\n$stack');
      }
      await _resetPlayer();
    }
  }

  Future<void> _resetPlayer() async {
    try {
      await _player.dispose();
    } catch (_) {}
    _player = AudioPlayer();
    _configured = false;
    try {
      await _ensureConfigured();
    } catch (_) {}
  }

  @override
  Future<void> dispose() => _player.dispose();
}
