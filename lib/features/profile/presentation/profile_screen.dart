import 'package:dementia_care/core/l10n/domain_labels.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/security/pin_dialogs.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/family_member.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/data/providers/repository_providers.dart';
import 'package:dementia_care/features/family/application/family_providers.dart';
import 'package:dementia_care/features/patient/application/daily_mood.dart';
import 'package:dementia_care/features/profile/application/profile_providers.dart';
import 'package:dementia_care/features/profile/presentation/profile_form.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:dementia_care/shared/widgets/async_value_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _editing = false;

  Future<void> _delete(UserProfile profile) async {
    final bool? confirmed = await showConfirmSheet(
      context: context,
      title: context.l10n.profileDeleteConfirmTitle,
      message: context.l10n.profileDeleteConfirmBody,
      confirmLabel: context.l10n.deleteButton,
      cancelLabel: context.l10n.profileKeep,
      destructive: true,
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(profileRepositoryProvider).deleteProfile(profile.id);
    await ref.read(dailyMoodServiceProvider).clearAll();
    ref.invalidate(profileProvider);
    ref.invalidate(familyMembersProvider(profile.id));
    ref.read(sessionControllerProvider.notifier).setPatientId(null);
  }

  Future<void> _openAssistant() async {
    final bool? unlocked = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => const _CaregiverPinDialog(),
    );
    if (unlocked == true && mounted) {
      ref.read(assistantUnlockedProvider.notifier).unlock();
      context.go(caregiverAiPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.profileTitle,
      navDestination: NavDestination.me,
      showBackButton: true,
      showProfileAction: false,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AsyncValueView<UserProfile?>(
            value: ref.watch(profileProvider),
            onRetry: () => ref.invalidate(profileProvider),
            builder: (UserProfile? profile) {
              if (profile == null) {
                return EmptyState(
                  icon: Icons.person_outline,
                  title: context.l10n.profileTitle,
                  message: context.l10n.onboardingSubtitle,
                );
              }
              if (_editing) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      context.l10n.profileEditTitle,
                      style: AppTypography.heading,
                    ),
                    const SizedBox(height: AppMetrics.s4),
                    ProfileForm(
                      initial: profile,
                      submitLabel: context.l10n.saveButton,
                      onSaved: (_) => setState(() => _editing = false),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  BigCard(
                    key: const Key('profile-details'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 72,
                              height: 72,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.gameMemory,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                profile.name.isEmpty
                                    ? '?'
                                    : profile.name.substring(0, 1).toUpperCase(),
                                style: AppTypography.display
                                    .copyWith(color: AppColors.ink),
                              ),
                            ),
                            const SizedBox(width: AppMetrics.space2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _DetailRow(
                                    label: context.l10n.onboardingNameLabel,
                                    value: profile.name,
                                  ),
                                  _DetailRow(
                                    label: context.l10n.onboardingAgeLabel,
                                    value: context.l10n.patientAge(profile.age),
                                  ),
                                  _DetailRow(
                                    label: context.l10n.onboardingGenderLabel,
                                    value: _genderLabel(context, profile),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppMetrics.s4),
                  SecondaryButton(
                    key: const Key('profile-edit-button'),
                    label: context.l10n.profileEditButton,
                    icon: Icons.edit_rounded,
                    onPressed: () => setState(() => _editing = true),
                  ),
                  const SizedBox(height: AppMetrics.space4),
                  Text(
                    context.l10n.profileFamilyTitle,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppMetrics.s3),
                  _FamilyList(patientId: profile.id),
                  const SizedBox(height: AppMetrics.s3),
                  SecondaryButton(
                    key: const Key('edit-family-button'),
                    label: context.l10n.editFamilyButton,
                    icon: Icons.edit_rounded,
                    onPressed: () =>
                        context.go('/family/edit/${profile.id}'),
                  ),
                  const SizedBox(height: AppMetrics.space4),
                  DestructiveButton(
                    key: const Key('profile-delete-button'),
                    label: context.l10n.profileDeleteButton,
                    onPressed: () => _delete(profile),
                  ),
                  const SizedBox(height: AppMetrics.s3),
                  SecondaryButton(
                    key: const Key('caregiver-assistant-button'),
                    label: context.l10n.caregiverAssistantButton,
                    icon: Icons.smart_toy_outlined,
                    onPressed: _openAssistant,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CaregiverPinDialog extends StatefulWidget {
  const _CaregiverPinDialog();

  @override
  State<_CaregiverPinDialog> createState() => _CaregiverPinDialogState();
}

class _CaregiverPinDialogState extends State<_CaregiverPinDialog> {
  static const String _pin = '1234';

  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String entered = _controller.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(entered)) {
      setState(() => _error = context.l10n.caregiverPinInvalid);
      return;
    }
    if (entered == _pin) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _error = context.l10n.caregiverPinMismatch);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.caregiverPinTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(context.l10n.caregiverPinBody),
          const SizedBox(height: AppMetrics.space2),
          PinField(
            key: const Key('caregiver-pin-field'),
            controller: _controller,
            label: context.l10n.pinLabel,
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppMetrics.s2),
            Text(
              _error!,
              style: AppTypography.label.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        SecondaryButton(
          label: context.l10n.cancelButton,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        PrimaryButton(
          key: const Key('caregiver-pin-submit'),
          label: context.l10n.unlockButton,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppMetrics.s1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTypography.label.copyWith(color: AppColors.ink2)),
          Text(value, style: AppTypography.body.copyWith(color: AppColors.ink)),
        ],
      ),
    );
  }
}

class _FamilyList extends ConsumerWidget {
  const _FamilyList({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<FamilyMember>>(
      value: ref.watch(familyMembersProvider(patientId)),
      onRetry: () => ref.invalidate(familyMembersProvider(patientId)),
      builder: (List<FamilyMember> members) {
        if (members.isEmpty) {
          return Text(
            context.l10n.noDataYet,
            style: AppTypography.body.copyWith(color: AppColors.textSecondary),
          );
        }
        return BigCard(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < members.length; i += 1) ...<Widget>[
                if (i > 0) const Divider(height: AppMetrics.s6),
                _FamilyRow(member: members[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FamilyRow extends StatelessWidget {
  const _FamilyRow({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        ClipOval(
          child: SizedBox(
            width: AppMetrics.s12,
            height: AppMetrics.s12,
            child: member.photoAssetPath == null
                ? const Icon(Icons.person, color: AppColors.textSecondary)
                : Image.asset(
                    member.photoAssetPath!,
                    fit: BoxFit.cover,
                    errorBuilder: imageLoadFallback,
                  ),
          ),
        ),
        const SizedBox(width: AppMetrics.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(member.name, style: AppTypography.title),
              Text(
                relationshipName(context.l10n, member.relationship),
                style: AppTypography.label.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _genderLabel(BuildContext context, UserProfile profile) {
  return switch (profile.gender) {
    UserGender.male => context.l10n.genderMale,
    UserGender.female => context.l10n.genderFemale,
    UserGender.other => context.l10n.genderOther,
  };
}
