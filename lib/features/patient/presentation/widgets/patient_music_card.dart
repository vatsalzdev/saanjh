import 'package:dementia_care/core/audio/music_player.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

String musicTrackTitle(AppLocalizations l10n, MusicTrack track) {
  return switch (track.titleKey) {
    'musicTrackMorning' => l10n.musicTrackMorning,
    'musicTrackEvening' => l10n.musicTrackEvening,
    'musicTrackGarden' => l10n.musicTrackGarden,
    _ => l10n.musicTitle,
  };
}

/// A quiet comfort strip. Music never autoplays, always shows the chosen tune,
/// and keeps play/pause, track selection and volume one label away.
class PatientMusicCard extends ConsumerStatefulWidget {
  const PatientMusicCard({super.key, required this.settings});

  final CareSettings settings;

  @override
  ConsumerState<PatientMusicCard> createState() => _PatientMusicCardState();
}

class _PatientMusicCardState extends ConsumerState<PatientMusicCard> {
  late MusicTrack _selected = musicTracks.first;
  late double _volume = widget.settings.musicVolume;
  bool _showTracks = false;
  bool _showVolume = false;
  bool _volumeWarningShown = false;

  Future<void> _toggle() async {
    final MusicController controller = ref.read(
      musicControllerProvider.notifier,
    );
    final MusicState current = ref.read(musicControllerProvider);
    final bool wasPlaying = current.isPlaying;
    if (current.trackId == _selected.id) {
      await controller.toggle();
    } else {
      await controller.setVolume(_volume);
      await controller.playTrack(_selected);
    }
    if (!mounted || !ref.read(musicControllerProvider).hasError) {
      return;
    }
    _showMusicError(
      wasPlaying && current.trackId == _selected.id
          ? context.l10n.musicControlError
          : context.l10n.musicStartError,
    );
  }

  Future<void> _setVolume(double value) async {
    setState(() => _volume = value);
    await ref.read(musicControllerProvider.notifier).setVolume(value);
    if (!mounted) {
      return;
    }
    final bool hasError = ref.read(musicControllerProvider).hasError;
    if (hasError && !_volumeWarningShown) {
      _volumeWarningShown = true;
      _showMusicError(context.l10n.musicControlError);
    } else if (!hasError) {
      _volumeWarningShown = false;
    }
  }

  void _showMusicError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MusicState state = ref.watch(musicControllerProvider);
    final bool isThisTrack = state.trackId == _selected.id;
    final bool playing = isThisTrack && state.isPlaying;
    final String selectedTitle = musicTrackTitle(context.l10n, _selected);

    final Widget controls = Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('music-toggle'),
          onPressed: state.isLoading ? null : _toggle,
          icon: Icon(
            playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
          label: Text(
            playing ? context.l10n.musicPause : context.l10n.musicPlay,
          ),
        ),
        TextButton.icon(
          key: const Key('music-change-track'),
          onPressed: () {
            setState(() {
              _showTracks = !_showTracks;
              if (_showTracks) {
                _showVolume = false;
              }
            });
          },
          icon: const Icon(Icons.music_note_rounded),
          label: Text(context.l10n.musicChooseTrack),
        ),
        TextButton.icon(
          key: const Key('music-volume-toggle'),
          onPressed: () {
            setState(() {
              _showVolume = !_showVolume;
              if (_showVolume) {
                _showTracks = false;
              }
            });
          },
          icon: const Icon(Icons.volume_up_rounded),
          label: Text(context.l10n.musicVolume),
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.brightLavender,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: const Icon(
                    Icons.music_note_rounded,
                    color: AppColors.deepBerry,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Semantics(
                        header: true,
                        child: Text(
                          context.l10n.musicTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        selectedTitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      if (playing) ...<Widget>[
                        const SizedBox(height: 3),
                        Text(
                          context.l10n.musicNowPlaying(selectedTitle),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.royalPlum,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (!widget.settings.musicEnabled) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                context.l10n.musicOffNote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ] else ...<Widget>[
              const SizedBox(height: 14),
              controls,
              if (_showTracks) ...<Widget>[
                const SizedBox(height: 18),
                Text(
                  context.l10n.musicChooseTrack,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final MusicTrack track in musicTracks)
                      ChoiceChip(
                        key: Key('music-track-${track.id}'),
                        label: Text(musicTrackTitle(context.l10n, track)),
                        selected: _selected.id == track.id,
                        onSelected: (bool selected) {
                          if (selected) {
                            setState(() => _selected = track);
                          }
                        },
                      ),
                  ],
                ),
              ],
              if (_showVolume) ...<Widget>[
                const SizedBox(height: 18),
                Semantics(
                  label: context.l10n.musicVolume,
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.volume_down_rounded),
                      Expanded(
                        child: Slider(
                          value: _volume,
                          divisions: 10,
                          label: '${(_volume * 100).round()}%',
                          onChanged: _setVolume,
                        ),
                      ),
                      const Icon(Icons.volume_up_rounded),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
