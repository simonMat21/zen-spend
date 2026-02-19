import 'package:hive/hive.dart';

part 'debt_model.g.dart';

@HiveType(typeId: 1)
class DebtModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String personName;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final bool isLent;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String note;

  @HiveField(6)
  final bool isReturn;

  DebtModel({
    required this.id,
    required this.personName,
    required this.amount,
    required this.isLent,
    required this.timestamp,
    this.note = '',
    this.isReturn = false,
  });

  /// Human-readable label for this debt type.
  String get typeLabel {
    if (isLent && !isReturn) return 'Lent';
    if (isLent && isReturn) return 'Got Back';
    if (!isLent && !isReturn) return 'Borrowed';
    return 'Gave Back';
  }
}
