import 'package:hive/hive.dart';

part 'recurring_transaction_model.g.dart';

@HiveType(typeId: 3)
class RecurringTransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String tag;

  @HiveField(3)
  final bool isGain;

  @HiveField(4)
  final String note;

  @HiveField(5)
  final String name; // e.g. "Netflix", "Pocket Money"

  RecurringTransactionModel({
    required this.id,
    required this.amount,
    required this.tag,
    required this.isGain,
    this.note = '',
    required this.name,
  });
}
