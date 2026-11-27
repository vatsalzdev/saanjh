import 'package:dementia_care/core/l10n/locale_controller.dart';
import 'package:dementia_care/core/l10n/supported_locales.dart';
import 'package:dementia_care/core/routing/app_router.dart';
import 'package:dementia_care/core/theme/app_motion.dart';
import 'package:dementia_care/core/theme/app_theme.dart';
import 'package:dementia_care/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SaanjhApp extends ConsumerWidget {
  const SaanjhApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Locale locale = ref.watch(localeProvider);
    return MaterialApp.router(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale: locale),
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (BuildContext context, Widget? child) =>
          MotionScope(child: child ?? const SizedBox.shrink()),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
