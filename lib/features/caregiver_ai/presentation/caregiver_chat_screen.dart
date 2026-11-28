import 'dart:async';

import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:dementia_care/shared/design/design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A caregiver-only space. The PIN gate lives on the profile screen and the
/// router; no patient-facing navigation reaches this screen.
class CaregiverChatScreen extends ConsumerStatefulWidget {
  const CaregiverChatScreen({super.key});

  @override
  ConsumerState<CaregiverChatScreen> createState() =>
      _CaregiverChatScreenState();
}

class _CaregiverChatScreenState extends ConsumerState<CaregiverChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) {
      return;
    }
    _input.clear();
    unawaited(ref.read(chatControllerProvider.notifier).send(text));
  }

  @override
  Widget build(BuildContext context) {
    final ChatState chat = ref.watch(chatControllerProvider);
    final AppLocalizations l10n = context.l10n;
    final bool showingPrompts = chat.messages.length == 1;

    return AppScaffold(
      key: const Key('caregiver-chat-screen'),
      title: l10n.caregiverChatTitle,
      showBackButton: true,
      showProfileAction: false,
      scrollable: false,
      actions: <Widget>[
        IconButton(
          key: const Key('caregiver-chat-clear'),
          icon: const Icon(Icons.delete_sweep_outlined),
          tooltip: l10n.caregiverClearChat,
          onPressed: () => ref.read(chatControllerProvider.notifier).clear(),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              key: const Key('caregiver-chat-list'),
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: AppMetrics.space2),
              itemCount: chat.messages.length + (showingPrompts ? 1 : 0),
              itemBuilder: (BuildContext context, int index) {
                if (index < chat.messages.length) {
                  return _MessageBubble(
                    message: chat.messages[index],
                    index: index,
                  );
                }
                return _SuggestedPrompts(onSelected: _send);
              },
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.fast),
            switchInCurve: AppMotion.curveOf(context, AppMotion.transition),
            switchOutCurve: AppMotion.curveOf(context, AppMotion.transition),
            child: chat.thinking
                ? _ThinkingRow(
                    key: const ValueKey<String>('thinking'),
                    label: l10n.caregiverThinking,
                  )
                : const SizedBox(key: ValueKey<String>('idle')),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgRaised,
              border: Border(top: BorderSide(color: AppColors.line, width: 2)),
            ),
            padding: const EdgeInsets.only(top: AppMetrics.space2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: TextField(
                    key: const Key('caregiver-chat-input'),
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    enabled: !chat.thinking,
                    decoration: InputDecoration(
                      hintText: l10n.caregiverChatHint,
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppMetrics.inputRadius,
                        ),
                        borderSide: const BorderSide(color: AppColors.line),
                      ),
                    ),
                    style: AppTypography.body,
                    onSubmitted: chat.thinking ? null : _send,
                  ),
                ),
                const SizedBox(width: AppMetrics.space2),
                PrimaryButton(
                  key: const Key('caregiver-chat-send'),
                  label: l10n.caregiverSend,
                  icon: Icons.send_rounded,
                  onPressed: chat.thinking
                      ? null
                      : () => _send(_input.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.index});

  final ChatMessage message;
  final int index;

  @override
  Widget build(BuildContext context) {
    final bool fromCaregiver = message.role == ChatRole.user;
    final Color background = fromCaregiver ? AppColors.primary : AppColors.surface;
    final Color foreground = fromCaregiver ? AppColors.onPrimary : AppColors.ink;

    return Align(
      alignment: fromCaregiver ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Container(
          key: Key('chat-bubble-${message.role.name}-$index'),
          margin: const EdgeInsets.symmetric(vertical: AppMetrics.s1),
          padding: const EdgeInsets.all(AppMetrics.s3),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppMetrics.chipRadius),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ambientShadow,
                offset: const Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Text(
            message.text,
            style: AppTypography.body.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}

class _ThinkingRow extends StatelessWidget {
  const _ThinkingRow({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppMetrics.space2),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(width: AppMetrics.space2),
            Text(
              label,
              style: AppTypography.label.copyWith(color: AppColors.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestedPrompts extends StatelessWidget {
  const _SuggestedPrompts({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<String> prompts = <String>[
      l10n.caregiverPrompt1,
      l10n.caregiverPrompt2,
      l10n.caregiverPrompt3,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppMetrics.space2),
      child: Wrap(
        spacing: AppMetrics.s2,
        runSpacing: AppMetrics.s2,
        children: <Widget>[
          for (final MapEntry<int, String> entry in prompts.asMap().entries)
            ActionChip(
              key: Key('caregiver-prompt-${entry.key}'),
              label: Text(entry.value),
              onPressed: () => onSelected(entry.value),
            ),
        ],
      ),
    );
  }
}
