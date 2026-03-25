import 'package:bytebudget/core/constants/transaction_type.dart';
import 'package:bytebudget/data/models/transaction_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

enum ExpenseTimeframe { oneWeek, oneMonth, threeMonths, sixMonths, oneYear, all }

enum _XAxisMode { weekday, dayMonth, month, year }

extension ExpenseTimeframeX on ExpenseTimeframe {
  String get label {
    switch (this) {
      case ExpenseTimeframe.oneWeek:
        return '1W';
      case ExpenseTimeframe.oneMonth:
        return '1M';
      case ExpenseTimeframe.threeMonths:
        return '3M';
      case ExpenseTimeframe.sixMonths:
        return '6M';
      case ExpenseTimeframe.oneYear:
        return '1Y';
      case ExpenseTimeframe.all:
        return 'ALL';
    }
  }
}

class Chart extends StatelessWidget {
  const Chart({super.key, required this.expenses, required this.timeframe});

  final List<TransactionModel> expenses;
  final ExpenseTimeframe timeframe;

  @override
  Widget build(BuildContext context) {
    final range = _buildRange(expenses: expenses, timeframe: timeframe);
    final spots = range.valuesByIndex.entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value))
        .toList();
    final maxY = _niceMaxY(spots);
    final rightInterval = (maxY / 5).clamp(200, maxY).toDouble();
    final bottomInterval = _bottomInterval(range.labels.length);

    return SizedBox(
      height: 220,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(40),
          borderRadius: BorderRadius.circular(12),
        ),
        child: LineChart(
          LineChartData(
            backgroundColor: Colors.transparent,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: rightInterval,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.white.withValues(alpha: 0.1),
                  strokeWidth: 1,
                );
              },
            ),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: bottomInterval,
                  reservedSize: 24,
                  getTitlesWidget: (value, meta) {
                    final index = value.round();
                    if (index < 0 || index >= range.labels.length) {
                      return const SizedBox.shrink();
                    }
                    if (!_shouldShowBottomTitle(
                      value: value,
                      interval: bottomInterval,
                      index: index,
                      lastIndex: range.labels.length - 1,
                    )) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 8,
                      child: Text(
                        range.labels[index],
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: rightInterval,
                  reservedSize: 35,
                  getTitlesWidget: (value, meta) {
                    if (value <= 0) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      space: 6,
                      child: Text(
                        _compactCurrency(value),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: (range.labels.length - 1).toDouble(),
            minY: 0,
            maxY: maxY,
            lineBarsData: [
              LineChartBarData(
                isCurved: true,
                curveSmoothness: 0.3,
                color: const Color(0xFFAF52DE),
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: false),
                shadow: const Shadow(
                  color: Color(0x80AF52DE),
                  blurRadius: 18,
                ),
                spots: spots,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartRangeData {
  const _ChartRangeData({
    required this.labels,
    required this.valuesByIndex,
  });

  final List<String> labels;
  final Map<int, double> valuesByIndex;
}

_ChartRangeData _buildRange({
  required List<TransactionModel> expenses,
  required ExpenseTimeframe timeframe,
}) {
  final today = _dateOnly(DateTime.now());
  final filteredExpenses = expenses
      .where((item) => item.type == TransactionType.expense)
      .toList();

  if (timeframe != ExpenseTimeframe.all) {
    final start = _startForPreset(timeframe, today);
    return _buildDailyRange(
      expenses: filteredExpenses,
      start: start,
      end: today,
      mode: _modeForPreset(timeframe),
    );
  }

  if (filteredExpenses.isEmpty) {
    return _buildDailyRange(
      expenses: filteredExpenses,
      start: today.subtract(const Duration(days: 6)),
      end: today,
      mode: _XAxisMode.weekday,
    );
  }

  final earliest = _dateOnly(
    filteredExpenses.map((item) => item.date).reduce(
          (a, b) => a.isBefore(b) ? a : b,
        ),
  );
  final spanDays = today.difference(earliest).inDays + 1;

  if (spanDays <= 7) {
    return _buildDailyRange(
      expenses: filteredExpenses,
      start: today.subtract(const Duration(days: 6)),
      end: today,
      mode: _XAxisMode.weekday,
    );
  }

  if (spanDays <= 31) {
    return _buildDailyRange(
      expenses: filteredExpenses,
      start: earliest,
      end: today,
      mode: _XAxisMode.dayMonth,
    );
  }

  if (spanDays <= 366) {
    return _buildMonthlyRange(
      expenses: filteredExpenses,
      start: earliest,
      end: today,
    );
  }

  return _buildYearlyRange(
    expenses: filteredExpenses,
    start: earliest,
    end: today,
  );
}

DateTime _startForPreset(ExpenseTimeframe timeframe, DateTime today) {
  switch (timeframe) {
    case ExpenseTimeframe.oneWeek:
      return today.subtract(const Duration(days: 6));
    case ExpenseTimeframe.oneMonth:
      return today.subtract(const Duration(days: 29));
    case ExpenseTimeframe.threeMonths:
      return today.subtract(const Duration(days: 89));
    case ExpenseTimeframe.sixMonths:
      return today.subtract(const Duration(days: 179));
    case ExpenseTimeframe.oneYear:
      return today.subtract(const Duration(days: 364));
    case ExpenseTimeframe.all:
      return today.subtract(const Duration(days: 6));
  }
}

_XAxisMode _modeForPreset(ExpenseTimeframe timeframe) {
  switch (timeframe) {
    case ExpenseTimeframe.oneWeek:
      return _XAxisMode.weekday;
    case ExpenseTimeframe.oneMonth:
      return _XAxisMode.dayMonth;
    case ExpenseTimeframe.threeMonths:
    case ExpenseTimeframe.sixMonths:
    case ExpenseTimeframe.oneYear:
    case ExpenseTimeframe.all:
      return _XAxisMode.month;
  }
}

_ChartRangeData _buildDailyRange({
  required List<TransactionModel> expenses,
  required DateTime start,
  required DateTime end,
  required _XAxisMode mode,
}) {
  final normalizedStart = _dateOnly(start);
  final normalizedEnd = _dateOnly(end);

  final dates = <DateTime>[];
  for (var date = normalizedStart;
      !date.isAfter(normalizedEnd);
      date = date.add(const Duration(days: 1))) {
    dates.add(date);
  }

  final labels = dates.map((date) => _labelForDate(date, mode)).toList();
  final valuesByIndex = <int, double>{for (var i = 0; i < dates.length; i++) i: 0};
  final indexByDateKey = <String, int>{};
  for (var i = 0; i < dates.length; i++) {
    indexByDateKey[_dateKey(dates[i])] = i;
  }

  for (final item in expenses) {
    final day = _dateOnly(item.date);
    if (day.isBefore(normalizedStart) || day.isAfter(normalizedEnd)) continue;
    final index = indexByDateKey[_dateKey(day)];
    if (index == null) continue;
    valuesByIndex[index] = (valuesByIndex[index] ?? 0) + item.amount.abs();
  }

  return _ChartRangeData(labels: labels, valuesByIndex: valuesByIndex);
}

_ChartRangeData _buildMonthlyRange({
  required List<TransactionModel> expenses,
  required DateTime start,
  required DateTime end,
}) {
  final startMonth = DateTime(start.year, start.month);
  final endMonth = DateTime(end.year, end.month);

  final months = <DateTime>[];
  var cursor = startMonth;
  while (!cursor.isAfter(endMonth)) {
    months.add(cursor);
    cursor = DateTime(cursor.year, cursor.month + 1);
  }

  final labels = months.map((month) => _labelForDate(month, _XAxisMode.month)).toList();
  final valuesByIndex = <int, double>{for (var i = 0; i < months.length; i++) i: 0};
  final indexByMonthKey = <String, int>{};
  for (var i = 0; i < months.length; i++) {
    indexByMonthKey[_monthKey(months[i])] = i;
  }

  for (final item in expenses) {
    final day = _dateOnly(item.date);
    if (day.isBefore(start) || day.isAfter(end)) continue;
    final index = indexByMonthKey[_monthKey(day)];
    if (index == null) continue;
    valuesByIndex[index] = (valuesByIndex[index] ?? 0) + item.amount.abs();
  }

  return _ChartRangeData(labels: labels, valuesByIndex: valuesByIndex);
}

_ChartRangeData _buildYearlyRange({
  required List<TransactionModel> expenses,
  required DateTime start,
  required DateTime end,
}) {
  final years = <int>[];
  for (var year = start.year; year <= end.year; year++) {
    years.add(year);
  }

  final labels = years.map((year) => year.toString()).toList();
  final valuesByIndex = <int, double>{for (var i = 0; i < years.length; i++) i: 0};
  final indexByYear = <int, int>{for (var i = 0; i < years.length; i++) years[i]: i};

  for (final item in expenses) {
    final day = _dateOnly(item.date);
    if (day.isBefore(start) || day.isAfter(end)) continue;
    final index = indexByYear[day.year];
    if (index == null) continue;
    valuesByIndex[index] = (valuesByIndex[index] ?? 0) + item.amount.abs();
  }

  return _ChartRangeData(labels: labels, valuesByIndex: valuesByIndex);
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String _dateKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _monthKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

String _labelForDate(DateTime date, _XAxisMode mode) {
  const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  const months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  switch (mode) {
    case _XAxisMode.weekday:
      return weekdays[date.weekday - 1];
    case _XAxisMode.dayMonth:
      return '${date.day}/${date.month}';
    case _XAxisMode.month:
      return months[date.month - 1];
    case _XAxisMode.year:
      return date.year.toString();
  }
}

double _niceMaxY(List<FlSpot> spots) {
  var maxValue = 0.0;
  for (final spot in spots) {
    if (spot.y > maxValue) maxValue = spot.y;
  }
  if (maxValue <= 0) return 1000;
  if (maxValue <= 1000) return 1000;
  final step = 1000.0;
  return (maxValue / step).ceil() * step;
}

double _bottomInterval(int totalPoints) {
  if (totalPoints <= 7) return 1;
  return (totalPoints / 6).ceilToDouble();
}

bool _shouldShowBottomTitle({
  required double value,
  required double interval,
  required int index,
  required int lastIndex,
}) {
  if (index == 0 || index == lastIndex) return true;
  if (interval <= 1) return true;
  final remainder = value % interval;
  return remainder.abs() < 0.001 || (interval - remainder).abs() < 0.001;
}

String _compactCurrency(double value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(0)}K';
  }
  return value.toStringAsFixed(0);
}
