import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../models/debt_model.dart';

// ── Events ──────────────────────────────────────────────────────────────────

abstract class DebtEvent extends Equatable {
  const DebtEvent();
  @override
  List<Object?> get props => [];
}

class LoadDebts extends DebtEvent {}

class AddDebt extends DebtEvent {
  final String personName;
  final double amount;
  final bool isLent;
  final bool isReturn;
  final String note;

  const AddDebt({
    required this.personName,
    required this.amount,
    required this.isLent,
    this.isReturn = false,
    this.note = '',
  });

  @override
  List<Object?> get props => [personName, amount, isLent, isReturn, note];
}

class DeleteDebt extends DebtEvent {
  final String id;
  const DeleteDebt(this.id);
  @override
  List<Object?> get props => [id];
}

// ── States ──────────────────────────────────────────────────────────────────

abstract class DebtState extends Equatable {
  const DebtState();
  @override
  List<Object?> get props => [];
}

class DebtInitial extends DebtState {}

class DebtLoaded extends DebtState {
  final List<DebtModel> debts;
  final Map<String, double>
  aggregated; // person -> net (positive = they owe you)
  final double totalLent;
  final double totalGotBack;
  final double totalBorrowed;
  final double totalGaveBack;

  const DebtLoaded({
    required this.debts,
    required this.aggregated,
    required this.totalLent,
    required this.totalGotBack,
    required this.totalBorrowed,
    required this.totalGaveBack,
  });

  @override
  List<Object?> get props => [
    debts,
    aggregated,
    totalLent,
    totalGotBack,
    totalBorrowed,
    totalGaveBack,
  ];
}

// ── BLoC ────────────────────────────────────────────────────────────────────

class DebtBloc extends Bloc<DebtEvent, DebtState> {
  final Box<DebtModel> debtBox;

  DebtBloc({required this.debtBox}) : super(DebtInitial()) {
    on<LoadDebts>(_onLoad);
    on<AddDebt>(_onAdd);
    on<DeleteDebt>(_onDelete);
  }

  Map<String, double> _aggregate() {
    final map = <String, double>{};
    for (final d in debtBox.values) {
      // XOR: lent (not return) and gaveBack (return, not lent) are positive
      final val = (d.isLent != d.isReturn) ? d.amount : -d.amount;
      map[d.personName] = (map[d.personName] ?? 0) + val;
    }
    return map;
  }

  double _totalLent() {
    double sum = 0;
    for (final d in debtBox.values) {
      if (d.isLent && !d.isReturn) sum += d.amount;
    }
    return sum;
  }

  double _totalGotBack() {
    double sum = 0;
    for (final d in debtBox.values) {
      if (d.isLent && d.isReturn) sum += d.amount;
    }
    return sum;
  }

  double _totalBorrowed() {
    double sum = 0;
    for (final d in debtBox.values) {
      if (!d.isLent && !d.isReturn) sum += d.amount;
    }
    return sum;
  }

  double _totalGaveBack() {
    double sum = 0;
    for (final d in debtBox.values) {
      if (!d.isLent && d.isReturn) sum += d.amount;
    }
    return sum;
  }

  List<DebtModel> _sorted() {
    final list = debtBox.values.toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  DebtLoaded _emitLoaded() => DebtLoaded(
    debts: _sorted(),
    aggregated: _aggregate(),
    totalLent: _totalLent(),
    totalGotBack: _totalGotBack(),
    totalBorrowed: _totalBorrowed(),
    totalGaveBack: _totalGaveBack(),
  );

  Future<void> _onLoad(LoadDebts event, Emitter<DebtState> emit) async {
    emit(_emitLoaded());
  }

  Future<void> _onAdd(AddDebt event, Emitter<DebtState> emit) async {
    final debt = DebtModel(
      id: const Uuid().v4(),
      personName: event.personName.trim(),
      amount: event.amount,
      isLent: event.isLent,
      isReturn: event.isReturn,
      timestamp: DateTime.now(),
      note: event.note,
    );
    await debtBox.put(debt.id, debt);
    emit(_emitLoaded());
  }

  Future<void> _onDelete(DeleteDebt event, Emitter<DebtState> emit) async {
    await debtBox.delete(event.id);
    emit(_emitLoaded());
  }
}
