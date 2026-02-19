import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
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
  final DateTime timestamp;

  @HiveField(6)
  final bool isRecurring;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.tag,
    required this.isGain,
    this.note = '',
    required this.timestamp,
    this.isRecurring = false,
  });

  TransactionModel copyWith({
    String? id,
    double? amount,
    String? tag,
    bool? isGain,
    String? note,
    DateTime? timestamp,
    bool? isRecurring,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      tag: tag ?? this.tag,
      isGain: isGain ?? this.isGain,
      note: note ?? this.note,
      timestamp: timestamp ?? this.timestamp,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }
}
