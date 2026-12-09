//  Gaze Interactive
//
//  Created by the eyeV app dev team.
//  Copyright © eyeV GmbH. All rights reserved.
//

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/gaze_click_sound_type.enum.dart';
import '../core/gaze_click_sound_volume.enum.dart';
import 'gaze_sound_player.dart';
import 'serial_job_queue.dart';

/// One preloaded player of the pool with its own serial job queue, so platform calls for one player never interleave.
class _ClickPlayer {
  _ClickPlayer() {
    // The default FramePositionUpdater polls getCurrentPosition over the platform channel on every frame while playing - useless for a click.
    player.positionUpdater = null;
    queue.run(_configure);
  }

  final AudioPlayer player = AudioPlayer();
  final SerialJobQueue queue = SerialJobQueue();

  /// Source generation currently loaded into [player].
  int? loadedGeneration;

  /// Volume last sent to the platform for this player.
  double? volume;

  Future<void> _configure() async {
    // ReleaseMode.stop: after a click the native player rewinds itself and keeps the source loaded, so no seek() is needed for the next one.
    await player.setReleaseMode(ReleaseMode.stop);
    // Android: a key click must not request audio focus (an IPC per press) and thereby pause the user's music. Everything except the focus
    // equals the defaults audioplayers uses. Must happen before setSource (changing the context re-prepares a loaded source). Other platforms
    // are not touched, so nothing changes there.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await player.setAudioContext(AudioContext(android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none)));
    }
  }

  Future<void> load(GazeClickSoundType type, int generation) async {
    await player.setSource(AssetSource(type.source));
    loadedGeneration = generation;
  }
}

/// [GazeSoundPlayer] on the audioplayers plugin, tuned for minimal latency.
///
/// A round-robin pool of [poolSize] preloaded players (default media player mode, no AudioPool / low latency mode) lets rapid presses overlap
/// instead of cutting each other off. A press picks the next player synchronously and chains its work (stop if still playing, resume) on that
/// player's own queue. A sound type change reloads all players behind a generation counter; a press queued behind a stale source is dropped
/// instead of playing the wrong sound. The players are created on the first click, never in the constructor.
class AudioplayersGazeSoundPlayer implements GazeSoundPlayer {
  /// Creates a player with a pool of [poolSize] players.
  AudioplayersGazeSoundPlayer({this.poolSize = 4});

  /// Number of pooled players.
  final int poolSize;

  List<_ClickPlayer>? _pool;
  int _next = 0;
  GazeClickSoundType? _type;

  /// Bumped on every sound type change; jobs of an older generation are dropped.
  int _generation = 0;

  List<_ClickPlayer> _ensurePool() {
    if (_pool != null) return _pool!;
    // The sound assets are addressed with their full `packages/...` path.
    AudioCache.instance.prefix = '';
    return _pool = List.generate(poolSize, (_) => _ClickPlayer());
  }

  /// Makes [type] the current type and (re)loads all players when it changed. Synchronous part only, returns the pool.
  List<_ClickPlayer> _prepare(GazeClickSoundType type) {
    final pool = _ensurePool();
    if (_type != type) {
      _type = type;
      final generation = ++_generation;
      for (final p in pool) {
        p.queue.run(() => p.load(type, generation));
      }
    }
    return pool;
  }

  @override
  Future<void> playClick({required GazeClickSoundType type, required GazeClickSoundVolume volume}) {
    if (volume == GazeClickSoundVolume.val0) return Future<void>.value();
    final pool = _prepare(type);
    final generation = _generation;
    final p = pool[_next];
    _next = nextPoolIndex(_next, pool.length);
    final normalizedVolume = volume.value / 10;
    return p.queue.run(() async {
      // The type changed after this press: the click would be the wrong sound.
      if (generation != _generation) return;
      // The initial load failed or was superseded: load once more rather than staying silent.
      if (p.loadedGeneration != generation) await p.load(type, generation);
      if (p.volume != normalizedVolume) {
        await p.player.setVolume(normalizedVolume);
        p.volume = normalizedVolume;
      }
      // Still ringing from an earlier press (the native completion that rewinds it has not arrived yet): stop() rewinds it, then restart.
      if (p.player.state == PlayerState.playing) await p.player.stop();
      await p.player.resume();
    });
  }
}
