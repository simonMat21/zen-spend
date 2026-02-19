import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../models/settings_model.dart';

// ── Events ──────────────────────────────────────────────────────────────────

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class ToggleTheme extends SettingsEvent {}

class AdjustBalance extends SettingsEvent {
  final double amount;
  final bool isAdd;
  const AdjustBalance({required this.amount, required this.isAdd});
  @override
  List<Object?> get props => [amount, isAdd];
}

// ── States ──────────────────────────────────────────────────────────────────

abstract class SettingsState extends Equatable {
  const SettingsState();
  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final bool isDarkMode;
  final double totalBalance;

  const SettingsLoaded({required this.isDarkMode, required this.totalBalance});

  @override
  List<Object?> get props => [isDarkMode, totalBalance];
}

// ── BLoC ────────────────────────────────────────────────────────────────────

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final Box<SettingsModel> settingsBox;

  SettingsBloc({required this.settingsBox}) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoad);
    on<ToggleTheme>(_onToggle);
    on<AdjustBalance>(_onAdjust);
  }

  SettingsModel get _settings {
    if (settingsBox.isEmpty) {
      settingsBox.put('main', SettingsModel());
    }
    return settingsBox.get('main')!;
  }

  Future<void> _onLoad(LoadSettings event, Emitter<SettingsState> emit) async {
    final s = _settings;
    emit(
      SettingsLoaded(isDarkMode: s.isDarkMode, totalBalance: s.totalBalance),
    );
  }

  Future<void> _onToggle(ToggleTheme event, Emitter<SettingsState> emit) async {
    final s = _settings;
    s.isDarkMode = !s.isDarkMode;
    await s.save();
    emit(
      SettingsLoaded(isDarkMode: s.isDarkMode, totalBalance: s.totalBalance),
    );
  }

  Future<void> _onAdjust(
    AdjustBalance event,
    Emitter<SettingsState> emit,
  ) async {
    final s = _settings;
    if (event.isAdd) {
      s.totalBalance += event.amount;
    } else {
      s.totalBalance -= event.amount;
    }
    await s.save();
    emit(
      SettingsLoaded(isDarkMode: s.isDarkMode, totalBalance: s.totalBalance),
    );
  }
}
