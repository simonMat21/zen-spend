# ZenSpend

> **Track your expenses mindfully.**

ZenSpend is a personal finance tracker built with Flutter. It lets you log income and expenses, visualise spending patterns, track money you've lent or borrowed, and automate recurring monthly transactions — all stored locally on-device with no account or internet connection required.

---

## Features

### Dashboard

- View your **total balance** at a glance
- Add **income or expense** transactions with a tag, amount, and optional note
- See the **10 most recent transactions** with gain/loss colour coding
- Swipe-to-delete individual transactions

### Analytics

- Filter transactions by **1 Month**, **1 Year**, or **Lifetime**
- **Cumulative balance line chart** showing spending/earning trends over time
- **Spending by tag bar chart** breaking down where money is going
- Full transaction list for the selected period

### Debts

- Track money you've **lent**, **got back**, **borrowed**, or **gave back**
- **Per-person net balance** — see at a glance who owes you and how much
- **Debt breakdown bar chart** (Lent / Got Back / Borrowed / Gave Back)
- Full debt history list with swipe-to-delete
- Debt transactions are automatically mirrored into your main ledger

### Settings

- **Dark / Light mode** toggle
- **Adjust base balance** (add or subtract a starting amount)
- **Manage tags** — add or remove custom spending categories
- **Manage people** — maintain a contacts list for debt tracking
- **Automatic transactions** — set up recurring monthly income/expense entries (e.g. Netflix subscription, pocket money) that are applied automatically on the 1st of each month

---

## Tech Stack

| Package                 | Purpose                                  |
| ----------------------- | ---------------------------------------- |
| `flutter`               | UI framework (Material 3)                |
| `flutter_bloc`          | State management (BLoC pattern)          |
| `hive` + `hive_flutter` | Local on-device NoSQL database           |
| `fl_chart`              | Line charts and bar charts               |
| `intl`                  | Date and number formatting               |
| `equatable`             | Value equality for BLoC events/states    |
| `uuid`                  | Unique ID generation for records         |
| `path_provider`         | Device path resolution (Hive dependency) |

---

## Project Structure

```
lib/
├── main.dart                  # App entry point, Hive init, BLoC providers
├── bloc/
│   ├── transaction_bloc.dart  # Transaction events, states, business logic
│   ├── debt_bloc.dart         # Debt events, states, aggregation logic
│   └── settings_bloc.dart     # Settings events, states, persistence
├── models/
│   ├── transaction_model.dart         # Hive model for transactions
│   ├── debt_model.dart                # Hive model for debts
│   ├── settings_model.dart            # Hive model for app settings
│   └── recurring_transaction_model.dart # Hive model for recurring entries
├── screens/
│   ├── dashboard_screen.dart  # Main dashboard UI
│   ├── analytics_screen.dart  # Charts and analytics UI
│   ├── debt_screen.dart       # Debt tracker UI
│   └── settings_screen.dart   # Settings UI
└── utils/
    └── tag_colors.dart        # Colour mapping for spending tags
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.10.3`
- Dart SDK `>=3.10.3`

### Run the app

```bash
# Install dependencies
flutter pub get

# Run code generation (Hive adapters)
dart run build_runner build --delete-conflicting-outputs

# Launch the app
flutter run
```

### Generate app icons

```bash
dart run flutter_launcher_icons
```

---

## Data Storage

All data is stored **locally on the device** using [Hive](https://pub.dev/packages/hive). No data is sent to any server. The following Hive boxes are used:

| Box               | Type                        | Contents                       |
| ----------------- | --------------------------- | ------------------------------ |
| `transactionsBox` | `TransactionModel`          | All income/expense entries     |
| `debtsBox`        | `DebtModel`                 | All debt/loan entries          |
| `settingsBox`     | `SettingsModel`             | Theme, balance, tags, people   |
| `recurringBox`    | `RecurringTransactionModel` | Automatic monthly transactions |
