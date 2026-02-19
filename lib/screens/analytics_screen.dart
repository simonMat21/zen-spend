import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/transaction_bloc.dart';
import '../models/transaction_model.dart';
import '../utils/tag_colors.dart';

enum TimePeriod { oneMonth, oneYear, lifetime }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  TimePeriod _period = TimePeriod.oneMonth;

  List<TransactionModel> _filter(List<TransactionModel> all) {
    final now = DateTime.now();
    switch (_period) {
      case TimePeriod.oneMonth:
        final cutoff = DateTime(now.year, now.month - 1, now.day);
        return all.where((t) => t.timestamp.isAfter(cutoff)).toList();
      case TimePeriod.oneYear:
        final cutoff = DateTime(now.year - 1, now.month, now.day);
        return all.where((t) => t.timestamp.isAfter(cutoff)).toList();
      case TimePeriod.lifetime:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state is! TransactionLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final filtered = _filter(state.transactions);
        final totalGain = filtered
            .where((t) => t.isGain)
            .fold<double>(0, (sum, t) => sum + t.amount);
        final totalLoss = filtered
            .where((t) => !t.isGain)
            .fold<double>(0, (sum, t) => sum + t.amount);

        // Build cumulative line chart spots
        final sorted = List<TransactionModel>.from(filtered)
          ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

        double cumulative = 0;
        final spots = <FlSpot>[];
        for (int i = 0; i < sorted.length; i++) {
          cumulative += sorted[i].isGain ? sorted[i].amount : -sorted[i].amount;
          spots.add(FlSpot(i.toDouble(), cumulative));
        }

        if (spots.isEmpty) {
          spots.add(const FlSpot(0, 0));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Time Period Filter ──
            Row(
              children: TimePeriod.values.map((p) {
                final label = switch (p) {
                  TimePeriod.oneMonth => '1 Month',
                  TimePeriod.oneYear => '1 Year',
                  TimePeriod.lifetime => 'Lifetime',
                };
                final selected = _period == p;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => setState(() => _period = p),
                      selectedColor: theme.colorScheme.primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // ── Summary Cards ──
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total Gain',
                    amount: totalGain,
                    color: const Color(0xFF4CAF50),
                    icon: Icons.trending_up,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Total Loss',
                    amount: totalLoss,
                    color: const Color(0xFFF44336),
                    icon: Icons.trending_down,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Line Chart ──
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 24, 16, 12),
                child: SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: _calcInterval(spots),
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: theme.dividerColor.withValues(alpha: 0.3),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 50,
                            getTitlesWidget: (value, _) => Text(
                              _formatCompact(value),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ),
                        bottomTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          preventCurveOverShooting: true,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6200EE), Color(0xFF03DAC6)],
                          ),
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF6200EE).withValues(alpha: 0.2),
                                const Color(0xFF03DAC6).withValues(alpha: 0.05),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Spending By Tag (Bar Chart) ──
            _buildTagBarChart(theme, filtered),

            const SizedBox(height: 24),

            // ── Transaction List ──
            Text(
              'Transactions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),

            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No transactions in this period')),
              )
            else
              ...filtered.map((tx) => _AnalyticsTile(tx: tx)),
          ],
        );
      },
    );
  }

  Widget _buildTagBarChart(ThemeData theme, List<TransactionModel> filtered) {
    // Aggregate spending (losses) per tag
    final tagSpend = <String, double>{};
    for (final tx in filtered) {
      if (!tx.isGain) {
        tagSpend[tx.tag] = (tagSpend[tx.tag] ?? 0) + tx.amount;
      }
    }

    if (tagSpend.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedTags = tagSpend.keys.toList()
      ..sort((a, b) => tagSpend[b]!.compareTo(tagSpend[a]!));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending by Tag',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 24, 16, 12),
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: tagSpend.values.reduce((a, b) => a > b ? a : b) * 1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipRoundedRadius: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final tag = sortedTags[group.x];
                        return BarTooltipItem(
                          '$tag\n₹${rod.toY.toStringAsFixed(0)}',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 46,
                        getTitlesWidget: (value, _) => Text(
                          _formatCompact(value),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= sortedTags.length) {
                            return const SizedBox.shrink();
                          }
                          final tag = sortedTags[idx];
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              tag.length > 6 ? '${tag.substring(0, 5)}…' : tag,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: theme.dividerColor.withValues(alpha: 0.3),
                      strokeWidth: 1,
                    ),
                  ),
                  barGroups: List.generate(sortedTags.length, (i) {
                    final tag = sortedTags[i];
                    final color = TagColors.colorFor(tag);
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: tagSpend[tag]!,
                          color: color,
                          width: sortedTags.length > 6 ? 14 : 22,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),

        // Legend
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: sortedTags.map((tag) {
            final color = TagColors.colorFor(tag);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$tag: ₹${tagSpend[tag]!.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  double _calcInterval(List<FlSpot> spots) {
    if (spots.length <= 1) return 1;
    final vals = spots.map((s) => s.y);
    final range =
        vals.reduce((a, b) => a > b ? a : b) -
        vals.reduce((a, b) => a < b ? a : b);
    if (range == 0) return 1;
    return (range / 5).ceilToDouble().clamp(1, double.infinity);
  }

  String _formatCompact(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: theme.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsTile extends StatelessWidget {
  final TransactionModel tx;
  const _AnalyticsTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = tx.isGain ? const Color(0xFF4CAF50) : const Color(0xFFF44336);
    final sign = tx.isGain ? '+' : '-';
    final dateStr = DateFormat('dd MMM yyyy').format(tx.timestamp);
    final tagColor = TagColors.colorFor(tx.tag);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(
            tx.isGain ? Icons.arrow_upward : Icons.arrow_downward,
            color: color,
          ),
        ),
        title: Text(
          '$sign₹${tx.amount.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Text(
                  '${tx.tag}  •  $dateStr',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            if (tx.note.isNotEmpty)
              Text(
                tx.note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
