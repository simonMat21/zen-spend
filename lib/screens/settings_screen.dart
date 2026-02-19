import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../bloc/settings_bloc.dart';
import '../bloc/transaction_bloc.dart';
import '../models/recurring_transaction_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _balanceController = TextEditingController();
  final _recurringNameController = TextEditingController();
  final _recurringAmountController = TextEditingController();
  String _recurringTag = 'Bills';
  bool _recurringIsGain = false;

  final List<String> _tags = [
    'Food',
    'Transport',
    'Rent',
    'Salary',
    'Shopping',
    'Bills',
    'Misc',
  ];

  @override
  void dispose() {
    _balanceController.dispose();
    _recurringNameController.dispose();
    _recurringAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recurringBox = Hive.box<RecurringTransactionModel>('recurringBox');

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is! SettingsLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Theme Toggle ──
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                child: SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    state.isDarkMode
                        ? 'Dark theme active'
                        : 'Light theme active',
                    style: theme.textTheme.bodySmall,
                  ),
                  secondary: Icon(
                    state.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    color: theme.colorScheme.primary,
                  ),
                  value: state.isDarkMode,
                  onChanged: (_) {
                    context.read<SettingsBloc>().add(ToggleTheme());
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Balance Adjustment ──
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
                        'Adjust Balance',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Current base balance: ₹${state.totalBalance.toStringAsFixed(2)}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _balanceController,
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
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _adjustBalance(true),
                              icon: const Icon(Icons.add),
                              label: const Text('Add'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4CAF50),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _adjustBalance(false),
                              icon: const Icon(Icons.remove),
                              label: const Text('Subtract'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF44336),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Automatic Transactions ──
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
                        'Automatic Transactions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'These will be applied on the 1st of every month.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),

                      TextField(
                        controller: _recurringNameController,
                        decoration: InputDecoration(
                          labelText: 'Name (e.g. Netflix, Pocket Money)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _recurringAmountController,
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

                      DropdownButtonFormField<String>(
                        initialValue: _recurringTag,
                        items: _tags
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _recurringTag = v!),
                        decoration: InputDecoration(
                          labelText: 'Tag',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Gain / Loss toggle
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _recurringIsGain = false),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: !_recurringIsGain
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
                                  'Loss',
                                  style: TextStyle(
                                    color: !_recurringIsGain
                                        ? Colors.white
                                        : const Color(0xFFF44336),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _recurringIsGain = true),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: _recurringIsGain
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
                                  'Gain',
                                  style: TextStyle(
                                    color: _recurringIsGain
                                        ? Colors.white
                                        : const Color(0xFF4CAF50),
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
                          onPressed: _addRecurring,
                          icon: const Icon(Icons.repeat),
                          label: const Text('Add Recurring Transaction'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // List of existing recurring transactions
                      ...recurringBox.values.map((r) {
                        final color = r.isGain
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFF44336);
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Icon(Icons.repeat, color: color),
                            title: Text(r.name),
                            subtitle: Text(
                              '${r.isGain ? '+' : '-'}₹${r.amount.toStringAsFixed(2)}  •  ${r.tag}',
                              style: TextStyle(color: color),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () {
                                recurringBox.delete(r.id);
                                setState(() {});
                              },
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _adjustBalance(bool isAdd) {
    final amount = double.tryParse(_balanceController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid positive amount')),
      );
      return;
    }
    context.read<SettingsBloc>().add(
      AdjustBalance(amount: amount, isAdd: isAdd),
    );
    // Also reload transactions so balance updates
    context.read<TransactionBloc>().add(LoadTransactions());
    _balanceController.clear();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isAdd
              ? '₹${amount.toStringAsFixed(2)} added to balance'
              : '₹${amount.toStringAsFixed(2)} subtracted from balance',
        ),
      ),
    );
  }

  void _addRecurring() {
    final name = _recurringNameController.text.trim();
    final amount = double.tryParse(_recurringAmountController.text.trim());

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a name')));
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid positive amount')),
      );
      return;
    }

    final recurring = RecurringTransactionModel(
      id: const Uuid().v4(),
      amount: amount,
      tag: _recurringTag,
      isGain: _recurringIsGain,
      note: '',
      name: name,
    );

    Hive.box<RecurringTransactionModel>(
      'recurringBox',
    ).put(recurring.id, recurring);
    _recurringNameController.clear();
    _recurringAmountController.clear();
    setState(() {});
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"$name" added as recurring transaction')),
    );
  }
}
