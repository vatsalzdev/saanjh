import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/privacy/privacy_consent_service.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showPrivacyNotice(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return Consumer(
        builder: (BuildContext context, WidgetRef ref, _) {
          final ThemeData theme = Theme.of(sheetContext);
          final AppLocalizations l10n = sheetContext.l10n;
          final bool acknowledged = ref.watch(privacyNoticeAcknowledgedProvider);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(
                          color: AppColors.blushRose,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.privacy_tip_outlined,
                          color: AppColors.deepBerry,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.privacyNoticeTitle,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.privacyNoticeBody, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Text(
                    l10n.backupPrivacyNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.notClinicalDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    ),
                  ),
                  if (!acknowledged) ...<Widget>[
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      key: const Key('privacy-acknowledge'),
                      onPressed: () async {
                        await ref
                            .read(privacyConsentServiceProvider)
                            .acknowledgePrivacyNotice();
                        ref.read(privacyNoticeAcknowledgedProvider.notifier).state =
                            true;
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(l10n.privacyConsentAcknowledge),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: <Widget>[
                      TextButton.icon(
                        onPressed: () {
                          showLicensePage(
                            context: sheetContext,
                            applicationName: l10n.appTitle,
                            applicationVersion: l10n.appVersionNumber,
                            applicationLegalese: l10n.notClinicalDisclaimer,
                          );
                        },
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(l10n.licensesLabel),
                      ),
                      TextButton(
                        key: const Key('privacy-close'),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text(l10n.closeButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
