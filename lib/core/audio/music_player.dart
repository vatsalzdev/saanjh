import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// A bundled, original instrumental loop.
class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.assetPath,
    required this.titleKey,
  });

  final String id;
  final String assetPath;
  final String titleKey;
}

const List<MusicTrack> musicTracks = <MusicTrack>[
  MusicTrack(
    id: 'morning_raag',
    assetPath: 'assets/audio/morning_raag.wav',
    titleKey: 'musicTrackMorning',
  ),
  MusicTrack(
    id: 'evening_gentle',
    assetPath: 'assets/audio/evening_gentle.wav',
    titleKey: 'musicTrackEvening',
  ),
  MusicTrack(
    id: 'garden_breeze',
    assetPath: 'assets/audio/garden_breeze.wav',
    titleKey: 'musicTrackGarden',
  ),
];

abstract interface class MusicService {
  Future<void> play(String assetPath);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<void> setVolume(double volume);

  Future<void> dispose();
}

class JustAudioMusicService implements MusicService {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> play(String assetPath) async {
    await _player.setAsset(assetPath);
    await _player.setLoopMode(LoopMode.one);
    // just_audio's play() future finishes when playback ends, not when it
    // starts. Waiting for it would leave the player stuck in a loading state.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() async {
    unawaited(_player.play());
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> dispose() => _player.dispose();
}

final Provider<MusicService> musicServiceProvider = Provider<MusicService>((
  Ref ref,
) {
  final MusicService service = JustAudioMusicService();
  ref.onDispose(service.dispose);
  return service;
});

class MusicState {
  const MusicState({
    this.trackId,
    this.isPlaying = false,
    this.isLoading = false,
    this.volume = 0.4,
    this.hasError = false,
  });

  final String? trackId;
  final bool isPlaying;
  final bool isLoading;
  final double volume;
  final bool hasError;

  MusicState copyWith({
    String? trackId,
    bool? isPlaying,
    bool? isLoading,
    double? volume,
    bool? hasError,
  }) {
    return MusicState(
      trackId: trackId ?? this.trackId,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      volume: volume ?? this.volume,
      hasError: hasError ?? this.hasError,
    );
  }
}

final NotifierProvider<MusicController, MusicState> musicControllerProvider =
    NotifierProvider<MusicController, MusicState>(MusicController.new);

class MusicController extends Notifier<MusicState> {
  @override
  MusicState build() => const MusicState();

  Future<void> toggle() async {
    final MusicState current = state;
    if (current.isLoading) {
      return;
    }
    if (current.isPlaying) {
      state = state.copyWith(isLoading: true, hasError: false);
      final bool ok = await _guard(
        () => ref.read(musicServiceProvider).pause(),
      );
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        hasError: !ok,
      );
      return;
    }
    if (current.trackId == null) {
      await playTrack(musicTracks.first);
      return;
    }

    state = state.copyWith(isLoading: true, hasError: false);
    final bool ok = await _guard(() async {
      await ref.read(musicServiceProvider).setVolume(current.volume);
      await ref.read(musicServiceProvider).resume();
    });
    // A failed resume must leave the button on Play, never stuck on Pause.
    state = state.copyWith(
      isPlaying: ok,
      isLoading: false,
      hasError: !ok,
    );
  }

  Future<void> playTrack(MusicTrack track) async {
    if (state.trackId == track.id && state.isPlaying) {
      return;
    }
    state = state.copyWith(
      trackId: track.id,
      isPlaying: false,
      isLoading: true,
      hasError: false,
    );
    final bool ok = await _guard(() async {
      final MusicService service = ref.read(musicServiceProvider);
      await service.setVolume(state.volume);
      await service.play(track.assetPath);
    });
    state = state.copyWith(
      isPlaying: ok,
      isLoading: false,
      hasError: !ok,
    );
  }

  Future<void> stop() async {
    final bool ok = await _guard(() => ref.read(musicServiceProvider).stop());
    state = state.copyWith(
      isPlaying: false,
      isLoading: false,
      hasError: !ok,
    );
  }

  Future<void> setVolume(double volume) async {
    final double clamped = volume.clamp(0.0, 1.0);
    final bool ok = await _guard(
      () => ref.read(musicServiceProvider).setVolume(clamped),
    );
    state = state.copyWith(volume: clamped, hasError: !ok);
  }

  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Object {
      return false;
    }
  }
}
