import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 2)
class SettingsModel extends HiveObject {
  @HiveField(0)
  bool isDarkMode;

  @HiveField(1)
  double totalBalance;

  @HiveField(2)
  DateTime? lastAutomationCheck;

  SettingsModel({
    this.isDarkMode = false,
    this.totalBalance = 0.0,
    this.lastAutomationCheck,
  });
}
