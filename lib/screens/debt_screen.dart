import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/debt_bloc.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/transaction_bloc.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  final _amountController = TextEditingController();
  final _personController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedPerson;
  // 0=Lent, 1=Got Back, 2=Borrowed, 3=Gave Back
  int _debtType = 0;

  bool get _isLent => _debtType <= 1;
  bool get _isReturn => _debtType == 1 || _debtType == 3;

  @override
  void dispose() {
    _amountController.dispose();
    _personController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _selectedPerson ?? _personController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a person name')));
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid positive amount')),
      );
      return;
    }

    final note = _noteController.text.trim();
    final labels = [
      'Lent to',
      'Got Back from',
      'Borrowed from',
      'Gave Back to',
    ];
    final debtLabel = labels[_debtType];
    final txNote = note.isNotEmpty
        ? '$debtLabel $name — $note'
        : '$debtLabel $name';

    // Lent: loss, Got Back: gain, Borrowed: gain, Gave Back: loss
    final txIsGain = _debtType == 1 || _debtType == 2;

    context.read<DebtBloc>().add(
      AddDebt(
        personName: name,
        amount: amount,
        isLent: _isLent,
        isReturn: _isReturn,
        note: note,
      ),
    );
    context.read<TransactionBloc>().add(
      AddTransaction(
        amount: amount,
        tag: 'Debt',
        isGain: txIsGain,
        note: txNote,
      ),
    );
    // Also add person to settings if new
    context.read<SettingsBloc>().add(AddPerson(name));
    _amountController.clear();
    _personController.clear();
    _noteController.clear();
    setState(() => _selectedPerson = null);
    FocusScope.of(context).unfocus();
  }

  Widget _buildTypeButton(
    int type,
    String label,
    Color color,
    ThemeData theme,
  ) {
    final selected = _debtType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _debtType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color : theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDebtBarChart(ThemeData theme, DebtLoaded state) {
    final data = {
      'Lent': state.totalLent,
      'Got Back': state.totalGotBack,
      'Borrowed': state.totalBorrowed,
      'Gave Back': state.totalGaveBack,
    };
    final colors = {
      'Lent': const Color(0xFF4CAF50),
      'Got Back': const Color(0xFF2196F3),
      'Borrowed': const Color(0xFFF44336),
      'Gave Back': const Color(0xFFFF9800),
    };
    final keys = data.keys.toList();
    final maxVal = data.values.fold<double>(0, (a, b) => a > b ? a : b);

    if (maxVal == 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Debt Breakdown',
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
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxVal * 1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipRoundedRadius: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final label = keys[group.x];
                        return BarTooltipItem(
                          '$label\n₹${rod.toY.toStringAsFixed(0)}',
                          const TextStyle(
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
                          if (idx < 0 || idx >= keys.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              keys[idx].length > 8
                                  ? '${keys[idx].substring(0, 7)}…'
                                  : keys[idx],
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
                  barGroups: List.generate(keys.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: data[keys[i]]!,
                          color: colors[keys[i]]!,
                          width: 22,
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: keys.map((k) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colors[k]!,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '$k: ₹${data[k]!.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  String _formatCompact(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<DebtBloc, DebtState>(
      builder: (context, state) {
        if (state is! DebtLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final debtPeople = state.aggregated.keys.toList();
        // Also get people from settings
        final settingsState = context.watch<SettingsBloc>().state;
        final settingsPeople = settingsState is SettingsLoaded
            ? settingsState.people
            : <String>[];
        // Merge both lists, deduplicate
        final people = <String>{...debtPeople, ...settingsPeople}.toList()
          ..sort();

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Summary Header ──
              Row(
                children: [
                  Expanded(
                    child: _DebtSummaryCard(
                      label: 'Money Owed to Me',
                      amount: state.totalLent - state.totalGotBack,
                      color: const Color(0xFF4CAF50),
                      icon: Icons.call_received,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DebtSummaryCard(
                      label: 'Money I Owe',
                      amount: state.totalBorrowed - state.totalGaveBack,
                      color: const Color(0xFFF44336),
                      icon: Icons.call_made,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Entry Form ──
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Debt Entry',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Person selector / new person
                      if (people.isNotEmpty)
                        DropdownButtonFormField<String>(
                          initialValue: _selectedPerson,
                          hint: const Text('Select a person'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('-- New Person --'),
                            ),
                            ...people.map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            ),
                          ],
                          onChanged: (v) {
                            setState(() {
                              _selectedPerson = v;
                              if (v != null) _personController.clear();
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Person',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                      if (_selectedPerson == null) ...[
                        if (people.isNotEmpty) const SizedBox(height: 12),
                        TextField(
                          controller: _personController,
                          decoration: InputDecoration(
                            labelText: 'Person Name',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Amount
                      TextField(
                        controller: _amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₹ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Lent / Got Back / Borrowed / Gave Back toggle
                      Row(
                        children: [
                          _buildTypeButton(
                            0,
                            'Lent',
                            const Color(0xFF4CAF50),
                            theme,
                          ),
                          const SizedBox(width: 8),
                          _buildTypeButton(
                            1,
                            'Got Back',
                            const Color(0xFF2196F3),
                            theme,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildTypeButton(
                            2,
                            'Borrowed',
                            const Color(0xFFF44336),
                            theme,
                          ),
                          const SizedBox(width: 8),
                          _buildTypeButton(
                            3,
                            'Gave Back',
                            const Color(0xFFFF9800),
                            theme,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Note
                      TextField(
                        controller: _noteController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Note (optional)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Entry'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Debt Breakdown Bar Chart ──
              _buildDebtBarChart(theme, state),

              const SizedBox(height: 24),

              // ── People List (aggregated) ──
              Text(
                'People',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              if (state.aggregated.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No debt records yet')),
                )
              else
                ...state.aggregated.entries.map((entry) {
                  final net = entry.value;
                  final color = net >= 0
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFFF44336);
                  final label = net >= 0 ? 'owes you' : 'you owe';
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Text(
                          entry.key[0].toUpperCase(),
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(label, style: theme.textTheme.bodySmall),
                      trailing: Text(
                        '₹${net.abs().toStringAsFixed(2)}',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 24),

              // ── Individual records ──
              Text(
                'All Records',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              ...state.debts.map((d) {
                final typeColors = {
                  'Lent': const Color(0xFF4CAF50),
                  'Got Back': const Color(0xFF2196F3),
                  'Borrowed': const Color(0xFFF44336),
                  'Gave Back': const Color(0xFFFF9800),
                };
                final typeIcons = {
                  'Lent': Icons.call_made,
                  'Got Back': Icons.call_received,
                  'Borrowed': Icons.call_received,
                  'Gave Back': Icons.call_made,
                };
                final typePrep = {
                  'Lent': 'Lent to',
                  'Got Back': 'Got Back from',
                  'Borrowed': 'Borrowed from',
                  'Gave Back': 'Gave Back to',
                };
                final tLabel = d.typeLabel;
                final color = typeColors[tLabel] ?? const Color(0xFF4CAF50);
                final icon = typeIcons[tLabel] ?? Icons.swap_horiz;
                final label = typePrep[tLabel] ?? tLabel;
                final dateStr = DateFormat('dd MMM yyyy').format(d.timestamp);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(icon, color: color),
                    title: Text(
                      '$label ${d.personName}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateStr, style: theme.textTheme.bodySmall),
                        if (d.note.isNotEmpty)
                          Text(
                            d.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${d.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () {
                            context.read<DebtBloc>().add(DeleteDebt(d.id));
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _DebtSummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _DebtSummaryCard({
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
                Icon(icon, color: color, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
