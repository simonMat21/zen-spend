import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../models/transaction_model.dart';
import '../../models/settings_model.dart';
import '../../models/recurring_transaction_model.dart';

// ── Events ──────────────────────────────────────────────────────────────────

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();
  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {}

class AddTransaction extends TransactionEvent {
  final double amount;
  final String tag;
  final bool isGain;
  final String note;

  const AddTransaction({
    required this.amount,
    required this.tag,
    required this.isGain,
    this.note = '',
  });

  @override
  List<Object?> get props => [amount, tag, isGain, note];
}

class DeleteTransaction extends TransactionEvent {
  final String id;
  const DeleteTransaction(this.id);
  @override
  List<Object?> get props => [id];
}

class ProcessRecurring extends TransactionEvent {}

// ── States ──────────────────────────────────────────────────────────────────

abstract class TransactionState extends Equatable {
  const TransactionState();
  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<TransactionModel> transactions;
  final double balance;

  const TransactionLoaded({required this.transactions, required this.balance});

  @override
  List<Object?> get props => [transactions, balance];
}

class TransactionError extends TransactionState {
  final String message;
  const TransactionError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── BLoC ────────────────────────────────────────────────────────────────────

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final Box<TransactionModel> transactionBox;
  final Box<SettingsModel> settingsBox;
  final Box<RecurringTransactionModel> recurringBox;

  TransactionBloc({
    required this.transactionBox,
    required this.settingsBox,
    required this.recurringBox,
  }) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoad);
    on<AddTransaction>(_onAdd);
    on<DeleteTransaction>(_onDelete);
    on<ProcessRecurring>(_onProcessRecurring);
  }

  SettingsModel get _settings {
    if (settingsBox.isEmpty) {
      settingsBox.put('main', SettingsModel());
    }
    return settingsBox.get('main')!;
  }

  double _computeBalance() {
    double sum = _settings.totalBalance;
    for (final t in transactionBox.values) {
      sum += t.isGain ? t.amount : -t.amount;
    }
    return sum;
  }

  List<TransactionModel> _sorted() {
    final list = transactionBox.values.toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  Future<void> _onLoad(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    try {
      emit(
        TransactionLoaded(transactions: _sorted(), balance: _computeBalance()),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAdd(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    final tx = TransactionModel(
      id: const Uuid().v4(),
      amount: event.amount,
      tag: event.tag,
      isGain: event.isGain,
      note: event.note,
      timestamp: DateTime.now(),
    );
    await transactionBox.put(tx.id, tx);
    emit(
      TransactionLoaded(transactions: _sorted(), balance: _computeBalance()),
    );
  }

  Future<void> _onDelete(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    await transactionBox.delete(event.id);
    emit(
      TransactionLoaded(transactions: _sorted(), balance: _computeBalance()),
    );
  }

  Future<void> _onProcessRecurring(
    ProcessRecurring event,
    Emitter<TransactionState> emit,
  ) async {
    final now = DateTime.now();
    final settings = _settings;
    final lastCheck = settings.lastAutomationCheck;

    if (lastCheck != null &&
        lastCheck.year == now.year &&
        lastCheck.month == now.month) {
      return; // already processed this month
    }

    // Only process on the 1st of the month (or first app open of the month)
    for (final recurring in recurringBox.values) {
      final tx = TransactionModel(
        id: const Uuid().v4(),
        amount: recurring.amount,
        tag: recurring.tag,
        isGain: recurring.isGain,
        note: '${recurring.name} (auto)',
        timestamp: DateTime(now.year, now.month, 1),
        isRecurring: true,
      );
      await transactionBox.put(tx.id, tx);
    }

    settings.lastAutomationCheck = now;
    await settings.save();

    emit(
      TransactionLoaded(transactions: _sorted(), balance: _computeBalance()),
    );
  }
}
