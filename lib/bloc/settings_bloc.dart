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

class AddTag extends SettingsEvent {
  final String tag;
  const AddTag(this.tag);
  @override
  List<Object?> get props => [tag];
}

class DeleteTag extends SettingsEvent {
  final String tag;
  const DeleteTag(this.tag);
  @override
  List<Object?> get props => [tag];
}

class AddPerson extends SettingsEvent {
  final String person;
  const AddPerson(this.person);
  @override
  List<Object?> get props => [person];
}

class DeletePerson extends SettingsEvent {
  final String person;
  const DeletePerson(this.person);
  @override
  List<Object?> get props => [person];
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
  final List<String> tags;
  final List<String> people;

  const SettingsLoaded({
    required this.isDarkMode,
    required this.totalBalance,
    required this.tags,
    required this.people,
  });

  @override
  List<Object?> get props => [isDarkMode, totalBalance, tags, people];
}

// ── BLoC ────────────────────────────────────────────────────────────────────

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final Box<SettingsModel> settingsBox;

  SettingsBloc({required this.settingsBox}) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoad);
    on<ToggleTheme>(_onToggle);
    on<AdjustBalance>(_onAdjust);
    on<AddTag>(_onAddTag);
    on<DeleteTag>(_onDeleteTag);
    on<AddPerson>(_onAddPerson);
    on<DeletePerson>(_onDeletePerson);
  }

  SettingsModel get _settings {
    if (settingsBox.isEmpty) {
      settingsBox.put('main', SettingsModel());
    }
    return settingsBox.get('main')!;
  }

  SettingsLoaded _emitState() {
    final s = _settings;
    return SettingsLoaded(
      isDarkMode: s.isDarkMode,
      totalBalance: s.totalBalance,
      tags: List<String>.from(s.tags),
      people: List<String>.from(s.people),
    );
  }

  Future<void> _onLoad(LoadSettings event, Emitter<SettingsState> emit) async {
    emit(_emitState());
  }

  Future<void> _onToggle(ToggleTheme event, Emitter<SettingsState> emit) async {
    final s = _settings;
    s.isDarkMode = !s.isDarkMode;
    await s.save();
    emit(_emitState());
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
    emit(_emitState());
  }

  Future<void> _onAddTag(AddTag event, Emitter<SettingsState> emit) async {
    final s = _settings;
    final tag = event.tag.trim();
    if (tag.isNotEmpty && !s.tags.contains(tag)) {
      s.tags.add(tag);
      await s.save();
    }
    emit(_emitState());
  }

  Future<void> _onDeleteTag(
    DeleteTag event,
    Emitter<SettingsState> emit,
  ) async {
    final s = _settings;
    s.tags.remove(event.tag);
    await s.save();
    emit(_emitState());
  }

  Future<void> _onAddPerson(
    AddPerson event,
    Emitter<SettingsState> emit,
  ) async {
    final s = _settings;
    final person = event.person.trim();
    if (person.isNotEmpty && !s.people.contains(person)) {
      s.people.add(person);
      await s.save();
    }
    emit(_emitState());
  }

  Future<void> _onDeletePerson(
    DeletePerson event,
    Emitter<SettingsState> emit,
  ) async {
    final s = _settings;
    s.people.remove(event.person);
    await s.save();
    emit(_emitState());
  }
}
