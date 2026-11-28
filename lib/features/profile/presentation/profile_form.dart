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
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

/// The only three questions the app ever asks. No phone, email, location or
/// diagnosis is collected.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({
    required this.submitLabel,
    required this.onSaved,
    this.initial,
    super.key,
  });

  final UserProfile? initial;
  final String submitLabel;
  final ValueChanged<UserProfile> onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name ?? '',
  );
  late final TextEditingController _age = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.age}',
  );
  late UserGender _gender = widget.initial?.gender ?? UserGender.other;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String name = _name.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    final int? age = int.tryParse(_age.text.trim());
    if (name.isEmpty) {
      setState(() => _error = context.l10n.onboardingNameError);
      return;
    }
    if (age == null || age < 5 || age > 110) {
      setState(() => _error = context.l10n.onboardingAgeError);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final UserProfile profile = UserProfile(
      id: widget.initial?.id ?? const Uuid().v4(),
      name: name,
      age: age,
      gender: _gender,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );
    await persistProfile(ref, profile);
    if (!mounted) {
      return;
    }
    widget.onSaved(profile);
  }

  @override
  Widget build(BuildContext context) {
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.onboardingNameLabel,
            style: AppTypography.label,
          ),
          const SizedBox(height: AppMetrics.s2),
          TextField(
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
          const SizedBox(height: AppMetrics.s4),
          Text(
            context.l10n.onboardingAgeLabel,
            style: AppTypography.label,
          ),
          const SizedBox(height: AppMetrics.s2),
          TextField(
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
          const SizedBox(height: AppMetrics.s4),
          Text(
            context.l10n.onboardingGenderLabel,
            style: AppTypography.label,
          ),
          const SizedBox(height: AppMetrics.s2),
          Wrap(
            spacing: AppMetrics.s2,
            runSpacing: AppMetrics.s2,
            children: <Widget>[
              for (final UserGender gender in UserGender.values)
                ChoiceChip(
                  key: Key('profile-gender-${gender.id}'),
                  label: Text(_genderLabel(context, gender)),
                  selected: _gender == gender,
                  onSelected: (bool _) => setState(() => _gender = gender),
                ),
            ],
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppMetrics.s3),
            Text(
              _error!,
              style: AppTypography.label.copyWith(color: AppColors.danger500),
            ),
          ],
          const SizedBox(height: AppMetrics.s6),
          PrimaryButton(
            key: const Key('profile-save-button'),
            label: widget.submitLabel,
            icon: Icons.check_rounded,
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}

String _genderLabel(BuildContext context, UserGender gender) {
  return switch (gender) {
    UserGender.male => context.l10n.genderMale,
    UserGender.female => context.l10n.genderFemale,
    UserGender.other => context.l10n.genderOther,
  };
}
