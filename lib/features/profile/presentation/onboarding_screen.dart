import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/data/models/user_gender.dart';
import 'package:dementia_care/data/models/user_profile.dart';
import 'package:dementia_care/features/profile/application/profile_providers.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// Three questions, one per screen, with one obvious Next action. Nothing
/// leaves the device.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _age = TextEditingController();
  UserGender _gender = UserGender.other;
  int _step = 0;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step == 0 &&
        _name.text.replaceAll(RegExp(r'\s+'), ' ').trim().isEmpty) {
      setState(() => _error = context.l10n.onboardingNameError);
      return;
    }
    if (_step == 1) {
      final int? age = int.tryParse(_age.text.trim());
      if (age == null || age < 5 || age > 110) {
        setState(() => _error = context.l10n.onboardingAgeError);
        return;
      }
    }
    if (_step < 2) {
      setState(() {
        _step += 1;
        _error = null;
      });
      return;
    }

    setState(() {
      _error = null;
      _saving = true;
    });
    final UserProfile profile = UserProfile(
      id: const Uuid().v4(),
      name: _name.text.replaceAll(RegExp(r'\s+'), ' ').trim(),
      age: int.parse(_age.text.trim()),
      gender: _gender,
      createdAt: DateTime.now(),
    );
    await persistProfile(ref, profile);
    if (!mounted) {
      return;
    }
    ref.read(sessionControllerProvider.notifier).setPatientId(profile.id);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: AppMetrics.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: AppMetrics.space2),
              Text(
                context.l10n.onboardingTitle,
                style: AppTypography.heading.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: AppMetrics.space2),
              Row(
                children: <Widget>[
                  for (int index = 0; index < 3; index += 1)
                    Expanded(
                      child: Container(
                        key: Key('onboarding-pill-$index'),
                        height: AppMetrics.space1,
                        margin: EdgeInsets.only(
                          right: index == 2 ? 0 : AppMetrics.space1,
                        ),
                        decoration: BoxDecoration(
                          color: index <= _step
                              ? AppColors.secondary
                              : AppColors.sunk,
                          borderRadius: BorderRadius.circular(
                            AppMetrics.pillRadius,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const SizedBox(height: AppMetrics.space5),
                          Semantics(
                            header: true,
                            child: Text(
                              _question(context),
                              style: AppTypography.display
                                  .copyWith(color: AppColors.ink),
                            ),
                          ),
                          const SizedBox(height: AppMetrics.space3),
                          BigCard(child: _answer(context)),
                          if (_error != null) ...<Widget>[
                            const SizedBox(height: AppMetrics.space2),
                            Text(
                              _error!,
                              style: AppTypography.label.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                key: const Key('profile-save-button'),
                label: context.l10n.continueButton,
                icon: Icons.arrow_forward_rounded,
                onPressed: _saving ? null : _next,
              ),
              const SizedBox(height: AppMetrics.space2),
              Text(
                context.l10n.onboardingPrivacyNote,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(color: AppColors.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _question(BuildContext context) => switch (_step) {
        0 => context.l10n.onboardingNameLabel,
        1 => context.l10n.onboardingAgeLabel,
        _ => context.l10n.onboardingGenderLabel,
      };

  Widget _answer(BuildContext context) => switch (_step) {
        0 => TextField(
            key: const Key('profile-name-field'),
            controller: _name,
            maxLength: 30,
            textInputAction: TextInputAction.next,
            style: AppTypography.body,
            decoration: InputDecoration(
              hintText: context.l10n.onboardingNameHint,
              counterText: '',
            ),
          ),
        1 => TextField(
            key: const Key('profile-age-field'),
            controller: _age,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: AppTypography.body,
            decoration: InputDecoration(
              hintText: context.l10n.onboardingAgeHint,
            ),
          ),
        _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final UserGender gender in UserGender.values) ...<Widget>[
                if (gender != UserGender.values.first)
                  const SizedBox(height: AppMetrics.space2),
                Semantics(
                  button: true,
                  selected: _gender == gender,
                  label: _genderLabel(context, gender),
                  child: InkWell(
                    key: Key('profile-gender-${gender.id}'),
                    onTap: () => setState(() => _gender = gender),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: AppMetrics.primaryTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppMetrics.space2,
                      ),
                      decoration: BoxDecoration(
                        color: _gender == gender
                            ? AppColors.secondary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(
                          AppMetrics.buttonRadius,
                        ),
                        border: Border.all(
                          color: _gender == gender
                              ? AppColors.secondaryEdge
                              : AppColors.line,
                          width: _gender == gender ? 4 : 2,
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _genderLabel(context, gender),
                        style: AppTypography.body,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
      };
}

String _genderLabel(BuildContext context, UserGender gender) {
  return switch (gender) {
    UserGender.male => context.l10n.genderMale,
    UserGender.female => context.l10n.genderFemale,
    UserGender.other => context.l10n.genderOther,
  };
}
