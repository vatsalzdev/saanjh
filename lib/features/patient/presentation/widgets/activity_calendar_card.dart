import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/core/theme/app_typography.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// A real month calendar: played days are green, quiet days stay grey.
class ActivityCalendarCard extends StatelessWidget {
  const ActivityCalendarCard({required this.days, super.key});

  final List<DailyProgress> days;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateTime now = DateTime.now();
    final String month = DateFormat.yMMMM(locale).format(now);

    return Semantics(
      key: const Key('activity-calendar'),
      container: true,
      label: '${context.l10n.activityCalendarTitle}, $month',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              context.l10n.activityCalendarTitle,
              style: AppTypography.title,
            ),
          ),
          const SizedBox(height: AppMetrics.s2),
          Text(month, style: AppTypography.label),
          const SizedBox(height: AppMetrics.s4),
          _WeekdayHeader(locale: locale),
          const SizedBox(height: AppMetrics.s1),
          for (final List<Widget> week in _weeks(days, now, locale))
            Padding(
              padding: const EdgeInsets.only(bottom: AppMetrics.s1),
              child: Row(children: week),
            ),
          const SizedBox(height: AppMetrics.s4),
          Wrap(
            spacing: AppMetrics.s4,
            runSpacing: AppMetrics.s1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const _LegendDot(color: AppColors.successSoft),
                  const SizedBox(width: AppMetrics.s1),
                  Text(
                    context.l10n.activityCalendarLegendPlayed,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const _LegendDot(color: AppColors.bgSunken),
                  const SizedBox(width: AppMetrics.s1),
                  Text(
                    context.l10n.activityCalendarLegendNoPlay,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<List<Widget>> _weeks(
    List<DailyProgress> days,
    DateTime now,
    String locale,
  ) {
    final List<Widget> cells = <Widget>[
      for (int index = 0; index < days.first.day.weekday - 1; index++)
        const Expanded(child: SizedBox.shrink()),
      for (final DailyProgress day in days)
        Expanded(
          child: _DayCell(
            day: day,
            isToday: _sameDay(day.day, now),
            locale: locale,
          ),
        ),
    ];
    final List<List<Widget>> weeks = <List<Widget>>[];
    for (int start = 0; start < cells.length; start += 7) {
      final int end = start + 7 > cells.length ? cells.length : start + 7;
      weeks.add(cells.sublist(start, end));
    }
    return weeks;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader({required this.locale});

  final String locale;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int weekday = 1; weekday <= 7; weekday++)
          Expanded(
            child: Semantics(
              label: DateFormat.EEEE(locale)
                  .format(DateTime(2021, 1, weekday + 3)),
              child: ExcludeSemantics(
                child: Center(
                  child: Text(
                    DateFormat.E(locale)
                        .format(DateTime(2021, 1, weekday + 3))
                        .substring(0, 1),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.locale,
  });

  final DailyProgress day;
  final bool isToday;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final bool played = day.sessions > 0;
    final String date = DateFormat.yMMMd(locale).format(day.day);
    final String label = played
        ? context.l10n.activityCalendarPlayed(date)
        : context.l10n.activityCalendarNoPlay(date);

    return Semantics(
      label: label,
      child: Container(
        key: Key(
          'activity-day-${progressDateKey(day.day)}-'
          '${played ? 'played' : 'empty'}',
        ),
        constraints: const BoxConstraints(minHeight: AppMetrics.secondaryTarget),
        margin: const EdgeInsets.all(AppMetrics.s1 / 2),
        decoration: BoxDecoration(
          color: played ? AppColors.successSoft : AppColors.bgSunken,
          borderRadius: BorderRadius.circular(AppMetrics.smallRadius),
          border: isToday
              ? Border.all(color: AppColors.accent500, width: 2)
              : null,
        ),
        child: Center(
          child: played
              ? const Icon(
                  Icons.check_rounded,
                  size: AppMetrics.s6,
                  color: AppColors.successDeep,
                )
              : Text(
                  day.day.day.toString(),
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppMetrics.s3,
      height: AppMetrics.s3,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outlineVariant),
      ),
    );
  }
}
