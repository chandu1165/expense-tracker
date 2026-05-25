import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/account.dart';
import '../models/budget.dart';
import '../models/reminder.dart';
import '../models/transaction.dart';
import '../services/local_storage_service.dart';
import '../utils/money.dart';

class AppState extends ChangeNotifier {
  AppState({LocalStorageService? storage})
    : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;
  final _uuid = const Uuid();

  bool _isReady = false;
  bool _isDarkMode = true;
  AppCurrency _currency = AppCurrency.inr;
  double _monthlyBudget = 70000;
  String _query = '';
  String _categoryFilter = 'All';
  String _sortMode = 'Newest';
  String? _pinCode;
  bool _appLockEnabled = false;
  bool _isLocked = false;
  List<MoneyTransaction> _transactions = [];
  List<Budget> _budgets = [];
  List<AppReminder> _reminders = [];

  bool get isReady => _isReady;
  bool get isDarkMode => _isDarkMode;
  AppCurrency get currency => _currency;
  double get monthlyBudget => _monthlyBudget;
  String get query => _query;
  String get categoryFilter => _categoryFilter;
  String get sortMode => _sortMode;
  List<MoneyTransaction> get transactions => List.unmodifiable(_transactions);
  List<Budget> get budgets => List.unmodifiable(_budgets);
  List<AppReminder> get reminders => List.unmodifiable(_reminders);
  bool get hasPin => _pinCode != null;
  bool get appLockEnabled => _appLockEnabled;
  bool get isLocked => _isLocked;
  List<WalletAccount> get accounts => defaultAccounts
      .map(
        (account) =>
            account.copyWith(initialBalance: accountBalance(account.name)),
      )
      .toList();

  Future<void> load() async {
    final loadedTransactions = await _storage.loadTransactions();
    _transactions = loadedTransactions.isEmpty
        ? _seedTransactions()
        : loadedTransactions;

    final loadedBudgets = await _storage.loadBudgets();
    _budgets = loadedBudgets.isEmpty ? _seedBudgets() : loadedBudgets;

    final loadedReminders = await _storage.loadReminders();
    _reminders = loadedReminders.isEmpty ? _seedReminders() : loadedReminders;

    _isDarkMode = await _storage.loadDarkMode();
    _currency = await _storage.loadCurrency();
    _monthlyBudget = await _storage.loadMonthlyBudget();
    _pinCode = await _storage.loadPin();
    _appLockEnabled = await _storage.loadAppLockEnabled();
    _isLocked = _appLockEnabled && _pinCode != null;
    _isReady = true;
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((item) => item.type == TransactionType.income)
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpenses => _transactions
      .where((item) => item.type == TransactionType.expense)
      .fold(0, (sum, item) => sum + item.amount);

  double get totalBalance => totalIncome - totalExpenses + 77000;
  double get savings => totalIncome - totalExpenses;
  double get monthlyBudgetUsed =>
      currentMonthExpenses.fold(0, (sum, item) => sum + item.amount);
  double get remainingBudget => monthlyBudget - monthlyBudgetUsed;

  List<MoneyTransaction> get currentMonthExpenses {
    final now = DateTime.now();
    return _transactions
        .where(
          (item) =>
              item.type == TransactionType.expense &&
              item.date.year == now.year &&
              item.date.month == now.month,
        )
        .toList();
  }

  List<MoneyTransaction> get recentTransactions {
    final sorted = [..._transactions]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(8).toList();
  }

  List<MoneyTransaction> get filteredTransactions {
    final lowerQuery = _query.trim().toLowerCase();
    var items = _transactions.where((item) {
      final matchesQuery =
          lowerQuery.isEmpty ||
          item.title.toLowerCase().contains(lowerQuery) ||
          item.notes.toLowerCase().contains(lowerQuery) ||
          item.paymentMethod.toLowerCase().contains(lowerQuery);
      final matchesCategory =
          _categoryFilter == 'All' || item.category == _categoryFilter;
      return matchesQuery && matchesCategory;
    }).toList();

    switch (_sortMode) {
      case 'Highest':
        items.sort((a, b) => b.amount.compareTo(a.amount));
      case 'Lowest':
        items.sort((a, b) => a.amount.compareTo(b.amount));
      default:
        items.sort((a, b) => b.date.compareTo(a.date));
    }
    return items;
  }

  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (final transaction in currentMonthExpenses) {
      totals.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return totals;
  }

  List<double> get weeklySpending {
    final today = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: 6 - index));
      return _transactions
          .where(
            (item) =>
                item.type == TransactionType.expense &&
                item.date.year == day.year &&
                item.date.month == day.month &&
                item.date.day == day.day,
          )
          .fold(0, (sum, item) => sum + item.amount);
    });
  }

  List<double> get monthlyComparison {
    final now = DateTime.now();
    return List.generate(6, (index) {
      final month = DateTime(now.year, now.month - 5 + index);
      return _transactions
          .where(
            (item) =>
                item.type == TransactionType.expense &&
                item.date.year == month.year &&
                item.date.month == month.month,
          )
          .fold(0, (sum, item) => sum + item.amount);
    });
  }

  String get highestExpenseCategory {
    if (categoryTotals.isEmpty) return 'No expenses yet';
    final entries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }

  String get smartSuggestionTitle {
    final budgetRatio = monthlyBudgetUsed / monthlyBudget;
    if (budgetRatio >= 1) return 'Budget alert';
    if (budgetRatio >= 0.75) return 'Slow down spending';
    if (savings > 0) return 'Savings opportunity';
    return 'Review your cash flow';
  }

  String get smartSuggestion {
    final budgetRatio = monthlyBudgetUsed / monthlyBudget;
    if (budgetRatio >= 1) {
      return 'You crossed this month\'s budget. Pause non-essential spending and review $highestExpenseCategory first.';
    }
    if (budgetRatio >= 0.75) {
      return 'You used ${(budgetRatio * 100).round()}% of this month\'s budget. Keep $highestExpenseCategory under control for the rest of the month.';
    }
    if (savings > 0) {
      final suggestedSaving = savings * 0.2;
      return 'You can move ${formatMoney(suggestedSaving, currency)} into savings or investments this month.';
    }
    return 'Expenses are higher than income. Start by reducing the largest category this week.';
  }

  List<String> get aiInsights {
    final insights = <String>[
      smartSuggestion,
      '$highestExpenseCategory is your highest category this month.',
    ];
    if (remainingBudget > 0) {
      insights.add(
        'You still have ${formatMoney(remainingBudget, currency)} available in this month\'s budget.',
      );
    } else {
      insights.add(
        'You are over budget by ${formatMoney(remainingBudget.abs(), currency)}.',
      );
    }
    final weeklyTotal = weeklySpending.fold<double>(
      0,
      (sum, value) => sum + value,
    );
    insights.add(
      'Your last 7 days of spending totals ${formatMoney(weeklyTotal, currency)}.',
    );
    return insights;
  }

  double accountBalance(String accountName) {
    final account = defaultAccounts.firstWhere(
      (item) => item.name == accountName,
    );
    final delta = _transactions
        .where((item) => item.paymentMethod == accountName)
        .fold<double>(0, (sum, item) {
          return item.type == TransactionType.income
              ? sum + item.amount
              : sum - item.amount;
        });
    return account.initialBalance + delta;
  }

  double budgetUsed(String category) {
    return currentMonthExpenses
        .where((item) => item.category == category)
        .fold(0, (sum, item) => sum + item.amount);
  }

  Budget budgetFor(String category) {
    return _budgets.firstWhere(
      (budget) => budget.category == category,
      orElse: () => Budget(category: category, limit: 5000),
    );
  }

  Future<void> addTransaction({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    required String paymentMethod,
    required String notes,
    required TransactionType type,
  }) async {
    final transaction = MoneyTransaction(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      date: date,
      paymentMethod: paymentMethod,
      notes: notes,
      type: type,
    );
    _transactions = [transaction, ..._transactions];
    await _persistTransactions();
  }

  Future<void> updateTransaction(MoneyTransaction updated) async {
    _transactions = _transactions
        .map(
          (transaction) => transaction.id == updated.id ? updated : transaction,
        )
        .toList();
    await _persistTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    _transactions = _transactions
        .where((transaction) => transaction.id != id)
        .toList();
    await _persistTransactions();
  }

  Future<void> setBudget(String category, double limit) async {
    final exists = _budgets.any((budget) => budget.category == category);
    if (exists) {
      _budgets = _budgets
          .map(
            (budget) => budget.category == category
                ? budget.copyWith(limit: limit)
                : budget,
          )
          .toList();
    } else {
      _budgets = [..._budgets, Budget(category: category, limit: limit)];
    }
    await _storage.saveBudgets(_budgets);
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double value) async {
    _monthlyBudget = value;
    await _storage.saveMonthlyBudget(value);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _storage.saveDarkMode(_isDarkMode);
    notifyListeners();
  }

  Future<void> setCurrency(AppCurrency currency) async {
    _currency = currency;
    await _storage.saveCurrency(currency);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _pinCode = pin;
    _appLockEnabled = true;
    _isLocked = false;
    await _storage.savePin(pin);
    await _storage.saveAppLockEnabled(true);
    notifyListeners();
  }

  Future<void> disablePin() async {
    _pinCode = null;
    _appLockEnabled = false;
    _isLocked = false;
    await _storage.clearPin();
    notifyListeners();
  }

  bool unlock(String pin) {
    final ok = _pinCode == pin;
    if (ok) {
      _isLocked = false;
      notifyListeners();
    }
    return ok;
  }

  void lockNow() {
    if (_appLockEnabled && _pinCode != null) {
      _isLocked = true;
      notifyListeners();
    }
  }

  Future<void> addReminder({
    required String title,
    required DateTime dueDate,
    required double amount,
    required String note,
  }) async {
    _reminders = [
      AppReminder(
        id: _uuid.v4(),
        title: title,
        dueDate: dueDate,
        amount: amount,
        note: note,
        isDone: false,
      ),
      ..._reminders,
    ];
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> toggleReminder(String id) async {
    _reminders = _reminders
        .map(
          (item) => item.id == id ? item.copyWith(isDone: !item.isDone) : item,
        )
        .toList();
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    _reminders = _reminders.where((item) => item.id != id).toList();
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> addReceiptFromText(String text) async {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final amountMatches = RegExp(r'(\d+(?:\.\d{1,2})?)')
        .allMatches(text.replaceAll(',', ''))
        .map((match) => double.tryParse(match.group(1)!))
        .whereType<double>()
        .toList();
    final amount = amountMatches.isEmpty
        ? 0.0
        : amountMatches.reduce((a, b) => a > b ? a : b);
    final title = lines.isEmpty ? 'Receipt expense' : lines.first;
    if (amount <= 0) {
      throw ArgumentError('No valid amount found in receipt text.');
    }
    await addTransaction(
      title: title,
      amount: amount,
      category: 'Shopping',
      date: DateTime.now(),
      paymentMethod: 'UPI',
      notes: 'Created from receipt scanner text',
      type: TransactionType.expense,
    );
  }

  Future<void> quickVoiceEntry(String phrase) async {
    final amountMatch = RegExp(r'(\d+(?:\.\d{1,2})?)').firstMatch(phrase);
    final amount = amountMatch == null
        ? 0.0
        : double.parse(amountMatch.group(1)!);
    if (amount <= 0) {
      throw ArgumentError('Say or type an amount, for example: food 250.');
    }
    final amountText = amountMatch!.group(0)!;
    final lower = phrase.toLowerCase();
    final category =
        [
          'Food',
          'Travel',
          'Shopping',
          'Bills',
          'Health',
          'Entertainment',
          'Education',
          'Investment',
          'Recharge',
          'Rent',
        ].firstWhere(
          (item) => lower.contains(item.toLowerCase()),
          orElse: () => 'Food',
        );
    final cleanedTitle = phrase
        .replaceAll(amountText, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    await addTransaction(
      title: cleanedTitle.isEmpty ? '$category expense' : cleanedTitle,
      amount: amount,
      category: category,
      date: DateTime.now(),
      paymentMethod: 'UPI',
      notes: 'Added from quick voice entry',
      type: TransactionType.expense,
    );
  }

  String createBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'transactions': _transactions.map((item) => item.toJson()).toList(),
      'budgets': _budgets.map((item) => item.toJson()).toList(),
      'reminders': _reminders.map((item) => item.toJson()).toList(),
      'monthlyBudget': _monthlyBudget,
      'currency': _currency.code,
      'darkMode': _isDarkMode,
    });
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategoryFilter(String value) {
    _categoryFilter = value;
    notifyListeners();
  }

  void setSortMode(String value) {
    _sortMode = value;
    notifyListeners();
  }

  Future<void> _persistTransactions() async {
    await _storage.saveTransactions(_transactions);
    notifyListeners();
  }

  List<AppReminder> _seedReminders() {
    final now = DateTime.now();
    return [
      AppReminder(
        id: _uuid.v4(),
        title: 'Credit card bill',
        dueDate: now.add(const Duration(days: 3)),
        amount: 3500,
        note: 'Pay before due date',
        isDone: false,
      ),
      AppReminder(
        id: _uuid.v4(),
        title: 'Daily expense review',
        dueDate: now,
        amount: 0,
        note: 'Check today\'s spending',
        isDone: false,
      ),
    ];
  }

  List<Budget> _seedBudgets() {
    return const [
      Budget(category: 'Food', limit: 7000),
      Budget(category: 'Travel', limit: 5000),
      Budget(category: 'Shopping', limit: 8000),
      Budget(category: 'Bills', limit: 9000),
      Budget(category: 'Health', limit: 4000),
      Budget(category: 'Entertainment', limit: 3500),
      Budget(category: 'Education', limit: 6000),
      Budget(category: 'Investment', limit: 12000),
      Budget(category: 'Recharge', limit: 1800),
      Budget(category: 'Rent', limit: 22000),
    ];
  }

  List<MoneyTransaction> _seedTransactions() {
    final now = DateTime.now();
    return [
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Monthly salary',
        amount: 85000,
        category: 'Salary',
        date: DateTime(now.year, now.month, 1),
        paymentMethod: 'Bank',
        notes: 'Primary salary credit',
        type: TransactionType.income,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Freelance design',
        amount: 12000,
        category: 'Additional Income',
        date: now.subtract(const Duration(days: 5)),
        paymentMethod: 'UPI',
        notes: 'Side project payment',
        type: TransactionType.income,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Apartment rent',
        amount: 21000,
        category: 'Rent',
        date: DateTime(now.year, now.month, 3),
        paymentMethod: 'Bank',
        notes: 'Monthly house rent',
        type: TransactionType.expense,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Groceries',
        amount: 2650,
        category: 'Food',
        date: now.subtract(const Duration(days: 1)),
        paymentMethod: 'UPI',
        notes: 'Weekly grocery run',
        type: TransactionType.expense,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Metro card recharge',
        amount: 800,
        category: 'Travel',
        date: now.subtract(const Duration(days: 2)),
        paymentMethod: 'Debit Card',
        notes: 'Commute balance top-up',
        type: TransactionType.expense,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Electricity bill',
        amount: 1850,
        category: 'Bills',
        date: now.subtract(const Duration(days: 4)),
        paymentMethod: 'UPI',
        notes: 'May bill payment',
        type: TransactionType.expense,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Mutual fund SIP',
        amount: 10000,
        category: 'Investment',
        date: DateTime(now.year, now.month, 7),
        paymentMethod: 'Bank',
        notes: 'Monthly SIP',
        type: TransactionType.expense,
      ),
      MoneyTransaction(
        id: _uuid.v4(),
        title: 'Movie night',
        amount: 1450,
        category: 'Entertainment',
        date: now.subtract(const Duration(days: 6)),
        paymentMethod: 'Credit Card',
        notes: 'Tickets and snacks',
        type: TransactionType.expense,
      ),
    ];
  }
}
