import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Locale-aware percentage for metrics and chart axes.
String formatPercent(BuildContext context, double value) {
  final String localeName = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.percentPattern(localeName).format(
    value.clamp(0.0, 1.0),
  );
}
