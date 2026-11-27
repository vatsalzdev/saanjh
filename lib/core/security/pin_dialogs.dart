import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/security/pin_service.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Gate for leaving Patient Mode or entering a protected caregiver/doctor area.
Future<bool> ensureCaregiverAccess(BuildContext context, WidgetRef ref) async {
  final PinService service = ref.read(pinServiceProvider);
  final bool configured;
  try {
    configured = await service.hasPin();
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.pinCheckError)),
      );
    }
    return false;
  }
  if (!context.mounted) {
    return false;
  }
  if (!configured) {
    return showPinSetupDialog(context, ref);
  }
  return showPinVerifyDialog(context, ref);
}

/// Prompts for the current PIN and, if correct, a new one.
Future<bool> showChangePinDialog(BuildContext context, WidgetRef ref) async {
  final bool verified = await showPinVerifyDialog(context, ref);
  if (!verified || !context.mounted) {
    return false;
  }
  return showPinSetupDialog(context, ref);
}

Future<bool> showPinVerifyDialog(BuildContext context, WidgetRef ref) {
  return showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _VerifyPinDialog(),
      ).then((bool? value) => value ?? false);
}

Future<bool> showPinSetupDialog(BuildContext context, WidgetRef ref) {
  final PinService service = ref.read(pinServiceProvider);
  return showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _SetupPinDialog(service: service),
      ).then((bool? value) => value ?? false);
}

class _SetupPinDialog extends StatefulWidget {
  const _SetupPinDialog({required this.service});

  final PinService service;

  @override
  State<_SetupPinDialog> createState() => _SetupPinDialogState();
}

class _SetupPinDialogState extends State<_SetupPinDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _firstPin;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = context.l10n;
    final String pin = _controller.text.trim();
    if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
      setState(() => _error = l10n.pinFourDigits);
      return;
    }
    if (_firstPin == null) {
      setState(() {
        _firstPin = pin;
        _error = null;
        _controller.clear();
      });
      return;
    }
    if (_firstPin != pin) {
      setState(() {
        _firstPin = null;
        _error = l10n.pinMismatch;
        _controller.clear();
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.setPin(pin);
      if (!mounted) {
        return;
      }
      _firstPin = null;
      _controller.clear();
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _controller.clear();
        _error = context.l10n.pinStorageError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool confirming = _firstPin != null;
    return AlertDialog(
      scrollable: true,
      title: Text(confirming ? l10n.pinConfirmTitle : l10n.pinSetTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(confirming ? l10n.pinConfirmBody : l10n.pinSetBody),
          const SizedBox(height: 12),
          Text(
            l10n.pinRecoveryNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          PinField(
            key: const Key('pin-setup-field'),
            controller: _controller,
            label: l10n.pinLabel,
            onSubmitted: (_) => _saving ? null : _submit(),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const Key('pin-setup-submit'),
          onPressed: _saving ? null : _submit,
          child: Text(confirming ? l10n.pinSave : l10n.continueButton),
        ),
      ],
    );
  }
}

class _VerifyPinDialog extends ConsumerStatefulWidget {
  const _VerifyPinDialog();

  @override
  ConsumerState<_VerifyPinDialog> createState() => _VerifyPinDialogState();
}

class _VerifyPinDialogState extends ConsumerState<_VerifyPinDialog> {
  PinService get _service => ref.read(pinServiceProvider);
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l10n = context.l10n;
    if (!RegExp(r'^\d{4}$').hasMatch(_controller.text)) {
      setState(() => _error = l10n.pinFourDigits);
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    final PinVerificationResult result;
    try {
      result = await _service.verify(_controller.text);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _checking = false;
        _error = l10n.pinCheckError;
        _controller.clear();
      });
      return;
    }
    if (!mounted) {
      return;
    }
    if (result.success) {
      _controller.clear();
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _checking = false;
      _controller.clear();
      if (result.locked) {
        _error = l10n.pinLocked;
      } else if (result.remainingAttempts != null) {
        _error = l10n.pinIncorrectRemaining(result.remainingAttempts!);
      } else {
        _error = l10n.pinIncorrect;
      }
    });
  }

  Future<void> _resetPin() async {
    final AppLocalizations l10n = context.l10n;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.pinResetTitle),
        content: Text(l10n.pinResetBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            key: const Key('pin-reset-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.pinResetAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _checking = true);
    try {
      await _service.clearPin();
    } on Object {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _error = l10n.pinSaveError;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.pinEnterTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.pinEnterBody),
          const SizedBox(height: 16),
          PinField(
            key: const Key('pin-verify-field'),
            controller: _controller,
            label: l10n.pinLabel,
            onSubmitted: (_) => _checking ? null : _submit(),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            key: const Key('pin-forgot'),
            onPressed: _checking ? null : _resetPin,
            child: Text(l10n.pinForgot),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _checking ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          key: const Key('pin-verify-submit'),
          onPressed: _checking ? null : _submit,
          child: Text(l10n.unlockButton),
        ),
      ],
    );
  }
}

class PinField extends StatelessWidget {
  const PinField({
    super.key,
    required this.controller,
    required this.label,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      enableSuggestions: false,
      autocorrect: false,
      inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, counterText: ''),
      onSubmitted: onSubmitted,
    );
  }
}
