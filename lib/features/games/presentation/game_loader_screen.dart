import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/whats_missing_screen.dart';
import 'package:dementia_care/features/games/presentation/where_does_it_belong_screen.dart';
import 'package:dementia_care/features/games/presentation/who_is_this_screen.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves the demo patient and their settings before opening a game.
class GameLoaderScreen extends ConsumerWidget {
  const GameLoaderScreen({super.key, required this.gameType});

  final GameType gameType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Patient?> patient = ref.watch(demoPatientProvider);
    return patient.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (Object error, StackTrace stackTrace) => Scaffold(
        appBar: AppBar(),
        body: AsyncValueView<Patient?>(
          value: patient,
          onRetry: () => ref.invalidate(demoPatientProvider),
          builder: (Patient? _) => const SizedBox.shrink(),
        ),
      ),
      data: (Patient? value) {
        if (value == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(context.l10n.caregiverPatientNotFound)),
          );
        }
        final AsyncValue<CareSettings> settings = ref.watch(
          patientSettingsProvider(value.id),
        );
        return settings.when(
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (Object error, StackTrace stackTrace) => Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () => context.go('/patient'),
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: context.l10n.backButton,
              ),
            ),
            body: AsyncValueView<CareSettings>(
              value: settings,
              onRetry: () =>
                  ref.invalidate(patientSettingsProvider(value.id)),
              builder: (CareSettings _) => const SizedBox.shrink(),
            ),
          ),
          data: (CareSettings careSettings) => switch (gameType) {
            GameType.memoryRecall => MemoryRecallScreen(
              patientId: value.id,
              settings: careSettings,
            ),
            GameType.whoIsThis => WhoIsThisScreen(
              patientId: value.id,
              settings: careSettings,
            ),
            GameType.whatsMissing => WhatsMissingScreen(
              patientId: value.id,
              settings: careSettings,
            ),
            GameType.whereDoesItBelong => WhereDoesItBelongScreen(
              patientId: value.id,
              settings: careSettings,
            ),
          },
        );
      },
    );
  }
}
