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

  DebtModel({
    required this.id,
    required this.personName,
    required this.amount,
    required this.isLent,
    required this.timestamp,
  });
}
