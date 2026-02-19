import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../bloc/debt_bloc.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  final _amountController = TextEditingController();
  final _personController = TextEditingController();
  String? _selectedPerson;
  bool _isLent = true;

  @override
  void dispose() {
    _amountController.dispose();
    _personController.dispose();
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

    context.read<DebtBloc>().add(
      AddDebt(personName: name, amount: amount, isLent: _isLent),
    );
    _amountController.clear();
    _personController.clear();
    setState(() => _selectedPerson = null);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<DebtBloc, DebtState>(
      builder: (context, state) {
        if (state is! DebtLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        final people = state.aggregated.keys.toList()..sort();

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
                      amount: state.totalLent,
                      color: const Color(0xFF4CAF50),
                      icon: Icons.call_received,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DebtSummaryCard(
                      label: 'Money I Owe',
                      amount: state.totalBorrowed,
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

                      // Lent / Borrowed toggle
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLent = true),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: _isLent
                                      ? const Color(0xFF4CAF50)
                                      : theme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF4CAF50,
                                    ).withValues(alpha: 0.5),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Lent',
                                  style: TextStyle(
                                    color: _isLent
                                        ? Colors.white
                                        : const Color(0xFF4CAF50),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isLent = false),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: !_isLent
                                      ? const Color(0xFFF44336)
                                      : theme.cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFF44336,
                                    ).withValues(alpha: 0.5),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Borrowed',
                                  style: TextStyle(
                                    color: !_isLent
                                        ? Colors.white
                                        : const Color(0xFFF44336),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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
                final color = d.isLent
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFF44336);
                final label = d.isLent ? 'Lent to' : 'Borrowed from';
                final dateStr = DateFormat('dd MMM yyyy').format(d.timestamp);
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      d.isLent ? Icons.call_received : Icons.call_made,
                      color: color,
                    ),
                    title: Text(
                      '$label ${d.personName}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(dateStr, style: theme.textTheme.bodySmall),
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
