import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Formats a date using the active locale. `intl` data for English is built in;
/// future locales should be initialized in `main()`.
String formatDate(BuildContext context, DateTime date) {
  final String localeName = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(localeName).format(date);
}
