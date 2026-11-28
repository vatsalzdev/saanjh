import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/care_settings.dart';
import 'package:dementia_care/data/models/patient.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/memory_recall_screen.dart';
import 'package:dementia_care/features/games/presentation/odd_one_out_screen.dart';
import 'package:dementia_care/features/games/presentation/whats_missing_screen.dart';
import 'package:dementia_care/features/games/presentation/where_does_it_belong_screen.dart';
import 'package:dementia_care/features/games/presentation/who_is_this_screen.dart';
import 'package:dementia_care/features/patient/application/patient_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves the demo patient and their settings before opening a game.
class GameLoaderScreen extends ConsumerWidget {
  const GameLoaderScreen({super.key, required this.gameType});

  final GameType gameType;

  Widget _shell(BuildContext context, Widget body) {
    return AppScaffold(
      title: gameTitle(context.l10n, gameType),
      showBackButton: true,
      onBack: () => context.go('/patient'),
      body: body,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Patient?> patient = ref.watch(demoPatientProvider);
    return patient.when(
      loading: () => _shell(context, const _LoadingState()),
      error: (Object error, StackTrace stackTrace) => _shell(
        context,
        AsyncValueView<Patient?>(
          value: patient,
          onRetry: () => ref.invalidate(demoPatientProvider),
          builder: (Patient? _) => const SizedBox.shrink(),
        ),
      ),
      data: (Patient? value) {
        if (value == null) {
          return _shell(
            context,
            Center(
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.caregiverPatientNotFound,
                  style: AppTypography.heading,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final AsyncValue<CareSettings> settings = ref.watch(
          patientSettingsProvider(value.id),
        );
        return settings.when(
          loading: () => _shell(context, const _LoadingState()),
          error: (Object error, StackTrace stackTrace) => _shell(
            context,
            AsyncValueView<CareSettings>(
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
            GameType.oddOneOut => OddOneOutScreen(
              patientId: value.id,
              settings: careSettings,
            ),
          },
        );
      },
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BigCard(
        child: Semantics(
          label: context.l10n.loadingLabel,
          child: const LoadingView(),
        ),
      ),
    );
  }
}
