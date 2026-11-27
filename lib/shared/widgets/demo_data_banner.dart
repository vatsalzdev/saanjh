import 'package:dementia_care/core/data_mode.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/shared/design/demo_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width notice shown on caregiver and doctor screens in demo builds.
/// The implementation now lives in the design system.
class DemoDataBanner extends ConsumerWidget {
  const DemoDataBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(dataModeProvider) != DataMode.sample) {
      return const SizedBox.shrink();
    }
    return const DemoBannerLocalized();
  }
}

/// Compact "Demo data" badge for the patient screen.
class DemoDataBadge extends StatelessWidget {
  const DemoDataBadge({super.key});

  @override
  Widget build(BuildContext context) => const DemoBannerLocalized(compact: true);
}
