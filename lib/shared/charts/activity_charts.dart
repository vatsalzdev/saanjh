import 'dart:math' as math;

import 'package:dementia_care/core/l10n/l10n_ext.dart';
import 'package:dementia_care/core/theme/app_colors.dart';
import 'package:dementia_care/core/utils/number_format.dart';
import 'package:dementia_care/features/dashboard/domain/activity_series.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a date label every fourth day for a two-week series, and every day
/// for short series. The last day is left unlabelled so wide text (large
/// system font) is never clipped at the right edge.
bool _showDayLabel(int index, int length) {
  if (length <= 7) {
    return true;
  }
  if (index == length - 1) {
    return false;
  }
  return index % 4 == 0;
}

/// Sessions per day for the last two weeks. No animation, no tooltips, and a
/// text summary for screen readers.
class SessionActivityChart extends StatelessWidget {
  const SessionActivityChart({super.key, required this.data});

  final List<DailyActivity> data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int totalSessions = data.fold<int>(
      0,
      (int sum, DailyActivity day) => sum + day.sessions,
    );
    if (totalSessions == 0) {
      return Text(
        context.l10n.noSessionsInRange,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceMuted,
        ),
      );
    }
    final int maxSessions = data.fold<int>(
      1,
      (int current, DailyActivity day) =>
          math.max(current, day.sessions),
    );
    final String localeName = Localizations.localeOf(context).toLanguageTag();

    return Semantics(
      label: context.l10n.chartSessionsSummary(totalSessions),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 210,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: (maxSessions + 1).toDouble(),
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: 8,
              barGroups: <BarChartGroupData>[
                for (int index = 0; index < data.length; index += 1)
                  BarChartGroupData(
                    x: index,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: data[index].sessions.toDouble(),
                        width: 12,
                        color: AppColors.primary500,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
              ],
              barTouchData: BarTouchData(enabled: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 1,
                getDrawingHorizontalLine: (double value) => const FlLine(
                  color: AppColors.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      if (value != value.roundToDouble()) {
                        return const SizedBox.shrink();
                      }
                      return Text(
                        value.toInt().toString(),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceMuted,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: 1,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final int index = value.toInt();
                      if (index < 0 || index >= data.length) {
                        return const SizedBox.shrink();
                      }
                      if (!_showDayLabel(index, data.length)) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateFormat.MMMd(
                            localeName,
                          ).format(data[index].day),
                          maxLines: 1,
                          softWrap: false,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}

/// First-try accuracy by day. Days without questions are left blank rather
/// than drawn as zero.
class AccuracyActivityChart extends StatelessWidget {
  const AccuracyActivityChart({super.key, required this.data});

  final List<DailyActivity> data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String localeName = Localizations.localeOf(context).toLanguageTag();
    final List<FlSpot> spots = <FlSpot>[
      for (int index = 0; index < data.length; index += 1)
        if (data[index].totalQuestions > 0)
          FlSpot(index.toDouble(), data[index].accuracy),
    ];
    if (spots.isEmpty) {
      return Text(
        context.l10n.noSessionsInRange,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceMuted,
        ),
      );
    }

    return Semantics(
      label: context.l10n.chartAccuracyTitle,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 210,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: (data.length - 1).toDouble(),
              minY: 0,
              maxY: 1,
              lineBarsData: <LineChartBarData>[
                LineChartBarData(
                  spots: spots,
                  isCurved: false,
                  color: AppColors.primary500,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter:
                        (
                          FlSpot spot,
                          double percent,
                          LineChartBarData bar,
                          int index,
                        ) => FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.accent500,
                          strokeWidth: 2,
                          strokeColor: AppColors.bgBase,
                        ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: <Color>[
                        AppColors.supportLavender.withValues(alpha: 0.28),
                        AppColors.supportSage.withValues(alpha: 0.12),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
              lineTouchData: const LineTouchData(enabled: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: 0.5,
                getDrawingHorizontalLine: (double value) => const FlLine(
                  color: AppColors.outlineVariant,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 72,
                    interval: 0.5,
                    getTitlesWidget: (double value, TitleMeta meta) => Text(
                      formatPercent(context, value),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: 1,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final int index = value.toInt();
                      if (index < 0 || index >= data.length) {
                        return const SizedBox.shrink();
                      }
                      if (!_showDayLabel(index, data.length)) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateFormat.MMMd(
                            localeName,
                          ).format(data[index].day),
                          maxLines: 1,
                          softWrap: false,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            duration: Duration.zero,
          ),
        ),
      ),
    );
  }
}
