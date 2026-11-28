import 'dart:math' as math;

import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/theme/app_metrics.dart';
import 'package:dementia_care/features/patient/domain/progress.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Seven colourful bars: one per day, including days with no play.
class WeekProgressChart extends StatelessWidget {
  const WeekProgressChart({super.key, required this.days});

  final List<DailyProgress> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String localeName = Localizations.localeOf(context).toLanguageTag();
    final int maxSessions = days.fold<int>(
      1,
      (int current, DailyProgress day) => math.max(current, day.sessions),
    );
    final String summary = days
        .map((DailyProgress day) =>
            '${DateFormat.E(localeName).format(day.day)} ${day.sessions}')
        .join(', ');

    return Semantics(
      label: summary,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 170,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: (maxSessions + 1).toDouble(),
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: AppMetrics.s2,
              barTouchData: BarTouchData(enabled: false),
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: 1,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final int index = value.toInt();
                      if (index < 0 || index >= days.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: AppMetrics.s1),
                        child: Text(
                          DateFormat.E(localeName).format(days[index].day),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: <BarChartGroupData>[
                for (int index = 0; index < days.length; index += 1)
                  BarChartGroupData(
                    x: index,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: days[index].sessions.toDouble(),
                        width: 18,
                        color: AppColors.chartSeries[index %
                            AppColors.chartSeries.length],
                        borderRadius: BorderRadius.circular(
                          AppMetrics.smallRadius,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
