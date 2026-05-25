import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/budget.dart';
import '../models/reminder.dart';
import '../models/transaction.dart';
import '../utils/money.dart';

class LocalStorageService {
  static const _transactionsKey = 'transactions';
  static const _budgetsKey = 'budgets';
  static const _darkModeKey = 'darkModePrimary';
  static const _currencyKey = 'currency';
  static const _monthlyBudgetKey = 'monthlyBudget';
  static const _pinKey = 'pinCode';
  static const _appLockKey = 'appLockEnabled';
  static const _remindersKey = 'reminders';

  Future<List<MoneyTransaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_transactionsKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) =>
              MoneyTransaction.fromJson(Map<String, Object?>.from(item as Map)),
        )
        .toList();
  }

  Future<void> saveTransactions(List<MoneyTransaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(transactions.map((item) => item.toJson()).toList());
    await prefs.setString(_transactionsKey, raw);
  }

  Future<void> replaceTransactions(List<MoneyTransaction> transactions) async {
    await saveTransactions(transactions);
  }

  Future<List<Budget>> loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_budgetsKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Budget.fromJson(Map<String, Object?>.from(item as Map)))
        .toList();
  }

  Future<void> saveBudgets(List<Budget> budgets) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(budgets.map((item) => item.toJson()).toList());
    await prefs.setString(_budgetsKey, raw);
  }

  Future<List<AppReminder>> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_remindersKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) =>
              AppReminder.fromJson(Map<String, Object?>.from(item as Map)),
        )
        .toList();
  }

  Future<void> saveReminders(List<AppReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(reminders.map((item) => item.toJson()).toList());
    await prefs.setString(_remindersKey, raw);
  }

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? true;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  Future<AppCurrency> loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_currencyKey) ?? AppCurrency.inr.code;
    return AppCurrency.values.firstWhere(
      (currency) => currency.code == code,
      orElse: () => AppCurrency.inr,
    );
  }

  Future<void> saveCurrency(AppCurrency currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, currency.code);
  }

  Future<double> loadMonthlyBudget() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_monthlyBudgetKey) ?? 70000;
  }

  Future<void> saveMonthlyBudget(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_monthlyBudgetKey, value);
  }

  Future<String?> loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<void> clearPin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.setBool(_appLockKey, false);
  }

  Future<bool> loadAppLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_appLockKey) ?? false;
  }

  Future<void> saveAppLockEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_appLockKey, value);
  }
}
