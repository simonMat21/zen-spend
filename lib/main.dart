import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/transaction_model.dart';
import 'models/debt_model.dart';
import 'models/settings_model.dart';
import 'models/recurring_transaction_model.dart';

import 'bloc/transaction_bloc.dart';
import 'bloc/debt_bloc.dart';
import 'bloc/settings_bloc.dart';

import 'screens/dashboard_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/debt_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register adapters
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(DebtModelAdapter());
  Hive.registerAdapter(SettingsModelAdapter());
  Hive.registerAdapter(RecurringTransactionModelAdapter());

  // Open boxes
  final transactionBox = await Hive.openBox<TransactionModel>(
    'transactionsBox',
  );
  final debtBox = await Hive.openBox<DebtModel>('debtsBox');
  final settingsBox = await Hive.openBox<SettingsModel>('settingsBox');
  final recurringBox = await Hive.openBox<RecurringTransactionModel>(
    'recurringBox',
  );

  // Ensure default settings exist
  if (settingsBox.isEmpty) {
    await settingsBox.put('main', SettingsModel());
  }

  runApp(
    ZenSpendApp(
      transactionBox: transactionBox,
      debtBox: debtBox,
      settingsBox: settingsBox,
      recurringBox: recurringBox,
    ),
  );
}

class ZenSpendApp extends StatelessWidget {
  final Box<TransactionModel> transactionBox;
  final Box<DebtModel> debtBox;
  final Box<SettingsModel> settingsBox;
  final Box<RecurringTransactionModel> recurringBox;

  const ZenSpendApp({
    super.key,
    required this.transactionBox,
    required this.debtBox,
    required this.settingsBox,
    required this.recurringBox,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              TransactionBloc(
                  transactionBox: transactionBox,
                  settingsBox: settingsBox,
                  recurringBox: recurringBox,
                )
                ..add(ProcessRecurring())
                ..add(LoadTransactions()),
        ),
        BlocProvider(
          create: (_) => DebtBloc(debtBox: debtBox)..add(LoadDebts()),
        ),
        BlocProvider(
          create: (_) =>
              SettingsBloc(settingsBox: settingsBox)..add(LoadSettings()),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          final isDark = settingsState is SettingsLoaded
              ? settingsState.isDarkMode
              : false;

          return MaterialApp(
            title: 'ZenSpend',
            debugShowCheckedModeBanner: false,
            theme: _lightTheme(),
            darkTheme: _darkTheme(),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: const MainShell(),
          );
        },
      ),
    );
  }

  ThemeData _lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorSchemeSeed: const Color(0xFF6200EE),
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  ThemeData _darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFF6200EE),
      scaffoldBackgroundColor: const Color(0xFF121212),
      cardTheme: CardThemeData(surfaceTintColor: Colors.transparent),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _screens = const [DashboardScreen(), AnalyticsScreen(), DebtScreen()];

  final _titles = const ['Dashboard', 'Analytics', 'Debts'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', height: 32),
            const SizedBox(width: 8),
            Text(_titles[_currentIndex]),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<SettingsBloc>(),
                    child: BlocProvider.value(
                      value: context.read<TransactionBloc>(),
                      child: Scaffold(
                        appBar: AppBar(
                          title: const Text('Settings'),
                          centerTitle: true,
                        ),
                        body: const SettingsScreen(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outlined),
            selectedIcon: Icon(Icons.people),
            label: 'Debts',
          ),
        ],
      ),
    );
  }
}
