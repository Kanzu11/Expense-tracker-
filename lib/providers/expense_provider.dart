import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  double _monthlyBudget = 2000.0;
  bool _isLoading = true;
  String _currency = '\$';

  List<Transaction> get transactions => _transactions;
  double get monthlyBudget => _monthlyBudget;
  bool get isLoading => _isLoading;
  String get currency => _currency;

  ExpenseProvider() {
    _init();
  }

  Future<void> _init() async {
    await loadSettings();
    await loadTransactions();
    _isLoading = false;
    notifyListeners();
  }

  // --- Storage Paths & File Handling ---
  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/transactions.json');
  }

  Future<void> loadTransactions() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> jsonList = jsonDecode(contents);
        _transactions = jsonList.map((json) => Transaction.fromJson(json)).toList();
        // Sort transactions descending by date
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      } else {
        // Add sample data for first run so the UI looks beautiful immediately
        _addSampleData();
        await saveTransactions();
      }
    } catch (e) {
      debugPrint("Error loading transactions: $e");
      _addSampleData();
    }
  }

  Future<void> saveTransactions() async {
    try {
      final file = await _localFile;
      final List<Map<String, dynamic>> jsonList =
          _transactions.map((tx) => tx.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
      await updateWidgetData();
    } catch (e) {
      debugPrint("Error saving transactions: $e");
    }
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _monthlyBudget = prefs.getDouble('monthlyBudget') ?? 2000.0;
      _currency = prefs.getString('currency') ?? '\$';
    } catch (e) {
      debugPrint("Error loading settings: $e");
    }
  }

  Future<void> setMonthlyBudget(double limit) async {
    _monthlyBudget = limit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthlyBudget', limit);
    await updateWidgetData();
    notifyListeners();
  }

  Future<void> setCurrency(String curr) async {
    _currency = curr;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', curr);
    notifyListeners();
  }

  // --- CRUD Operations ---
  Future<void> addTransaction(Transaction tx) async {
    _transactions.add(tx);
    // Sort descending by date
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    await saveTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((tx) => tx.id == id);
    await saveTransactions();
    notifyListeners();
  }

  // --- Financial Calculations ---
  double get totalIncome => _transactions
      .where((tx) => tx.type == TransactionType.income)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalExpenses => _transactions
      .where((tx) => tx.type == TransactionType.expense)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get currentMonthExpenses {
    final now = DateTime.now();
    return _transactions
        .where((tx) =>
            tx.type == TransactionType.expense &&
            tx.date.year == now.year &&
            tx.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get currentMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where((tx) =>
            tx.type == TransactionType.income &&
            tx.date.year == now.year &&
            tx.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Budget status: 0 = Normal (< 80%), 1 = Warning (80% - 100%), 2 = Exceeded (>= 100%)
  int get budgetAlertStatus {
    if (_monthlyBudget <= 0) return 0;
    final ratio = currentMonthExpenses / _monthlyBudget;
    if (ratio >= 1.0) return 2;
    if (ratio >= 0.8) return 1;
    return 0;
  }

  double get budgetProgressPercentage {
    if (_monthlyBudget <= 0) return 0.0;
    return (currentMonthExpenses / _monthlyBudget).clamp(0.0, 1.0);
  }

  // --- Widget Integration Service ---
  Future<void> updateWidgetData() async {
    try {
      final double currentSpend = currentMonthExpenses;
      final double budget = _monthlyBudget;
      final double remaining = (budget - currentSpend).clamp(0.0, budget);

      // Save data for Android Widget
      await HomeWidget.saveWidgetData<String>('widget_currency', _currency);
      await HomeWidget.saveWidgetData<double>('widget_monthly_spending', currentSpend);
      await HomeWidget.saveWidgetData<double>('widget_monthly_budget', budget);
      await HomeWidget.saveWidgetData<double>('widget_remaining_budget', remaining);

      // Trigger Widget Redraw
      await HomeWidget.updateWidget(
        name: 'HomeScreenWidgetProvider',
        androidName: 'HomeScreenWidgetProvider',
        iOSName: 'HomeScreenWidget',
      );
    } catch (e) {
      debugPrint("Error updating home widget data: $e");
    }
  }

  // --- Report Generation (Weekly Monday Reports & Monthly Reports) ---
  
  // Weekly reports start on Monday and end on Sunday
  List<Map<String, dynamic>> getWeeklyMondayReports() {
    if (_transactions.isEmpty) return [];

    // Group transactions by ISO week (Monday to Sunday)
    final Map<String, List<Transaction>> grouped = {};
    for (var tx in _transactions) {
      final monday = tx.date.subtract(Duration(days: tx.date.weekday - 1));
      final weekKey = "${monday.year}-W${_getWeekOfYear(monday)} (Mon ${monday.month}/${monday.day})";
      if (!grouped.containsKey(weekKey)) {
        grouped[weekKey] = [];
      }
      grouped[weekKey]!.add(tx);
    }

    final List<Map<String, dynamic>> reports = [];
    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a)); // Sort latest week first

    for (var key in keys) {
      final txs = grouped[key]!;
      double income = 0.0;
      double spending = 0.0;
      final Map<String, double> categorySpending = {};

      for (var tx in txs) {
        if (tx.type == TransactionType.income) {
          income += tx.amount;
        } else {
          spending += tx.amount;
          categorySpending[tx.category] = (categorySpending[tx.category] ?? 0.0) + tx.amount;
        }
      }

      String topCategory = 'None';
      double maxSpent = 0.0;
      categorySpending.forEach((cat, amt) {
        if (amt > maxSpent) {
          maxSpent = amt;
          topCategory = cat;
        }
      });

      reports.add({
        'weekName': key,
        'income': income,
        'spending': spending,
        'net': income - spending,
        'topCategory': topCategory,
        'topCategoryAmount': maxSpent,
        'transactionCount': txs.length,
      });
    }

    return reports;
  }

  List<Map<String, dynamic>> getMonthlyReports() {
    if (_transactions.isEmpty) return [];

    final Map<String, List<Transaction>> grouped = {};
    for (var tx in _transactions) {
      final monthKey = "${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}";
      if (!grouped.containsKey(monthKey)) {
        grouped[monthKey] = [];
      }
      grouped[monthKey]!.add(tx);
    }

    final List<Map<String, dynamic>> reports = [];
    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    for (var key in keys) {
      final txs = grouped[key]!;
      double income = 0.0;
      double spending = 0.0;
      final Map<String, double> categorySpending = {};

      for (var tx in txs) {
        if (tx.type == TransactionType.income) {
          income += tx.amount;
        } else {
          spending += tx.amount;
          categorySpending[tx.category] = (categorySpending[tx.category] ?? 0.0) + tx.amount;
        }
      }

      String topCategory = 'None';
      double maxSpent = 0.0;
      categorySpending.forEach((cat, amt) {
        if (amt > maxSpent) {
          maxSpent = amt;
          topCategory = cat;
        }
      });

      reports.add({
        'monthKey': key,
        'income': income,
        'spending': spending,
        'net': income - spending,
        'topCategory': topCategory,
        'topCategoryAmount': maxSpent,
        'transactionCount': txs.length,
      });
    }

    return reports;
  }

  int _getWeekOfYear(DateTime date) {
    final dayOfYear = int.parse(DateFormat("D").format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  // --- Sample Data Creator ---
  void _addSampleData() {
    final now = DateTime.now();
    _transactions = [
      Transaction(
        id: '1',
        title: 'Salary Deposit',
        amount: 3200.0,
        date: now.subtract(Duration(days: now.weekday - 1)), // This week Monday
        category: 'Work',
        type: TransactionType.income,
        note: 'Monthly salary from Acme Corp',
      ),
      Transaction(
        id: '2',
        title: 'Whole Foods Grocery',
        amount: 145.50,
        date: now.subtract(Duration(days: 1)),
        category: 'Food',
        type: TransactionType.expense,
        note: 'Weekly essentials and snacks',
      ),
      Transaction(
        id: '3',
        title: 'Electric Bill',
        amount: 85.0,
        date: now.subtract(Duration(days: 4)),
        category: 'Bills',
        type: TransactionType.expense,
        note: 'June power utility',
      ),
      Transaction(
        id: '4',
        title: 'Freelance Design Web',
        amount: 450.0,
        date: now.subtract(Duration(days: 5)),
        category: 'Side Hustle',
        type: TransactionType.income,
        note: 'Landing page design work',
      ),
      Transaction(
        id: '5',
        title: 'Netflix Subscription',
        amount: 19.99,
        date: now.subtract(Duration(days: 8)),
        category: 'Entertainment',
        type: TransactionType.expense,
        note: 'Premium UHD plan',
      ),
      Transaction(
        id: '6',
        title: 'Shell Gas Refill',
        amount: 55.0,
        date: now.subtract(Duration(days: 10)),
        category: 'Transport',
        type: TransactionType.expense,
        note: 'Full tank refill',
      ),
      Transaction(
        id: '7',
        title: 'Gourmet Sushi Dinner',
        amount: 120.0,
        date: now.subtract(Duration(days: 12)),
        category: 'Food',
        type: TransactionType.expense,
        note: 'Birthday celebration dinner',
      ),
      Transaction(
        id: '8',
        title: 'Gym Membership',
        amount: 60.0,
        date: now.subtract(Duration(days: 20)),
        category: 'Health',
        type: TransactionType.expense,
        note: 'Monthly fitness pass',
      ),
    ];
  }
}

