import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/supabase_service.dart';
import '../services/java_backend_service.dart';

class ExpenseProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final JavaBackendService _javaBackendService = JavaBackendService();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  DateTime _selectedMonth = DateTime.now();

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  DateTime get selectedMonth => _selectedMonth;

  // Computed properties
  double get totalExpenses => _expenses
      .where((e) => !e.isIncome)
      .fold(0, (sum, e) => sum + e.amount);

  double get totalIncome => _expenses
      .where((e) => e.isIncome)
      .fold(0, (sum, e) => sum + e.amount);

  double get balance => totalIncome - totalExpenses;

  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (var expense in _expenses.where((e) => !e.isIncome)) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = month;
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    try {
      final startDate = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
      final endDate = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

      _expenses = await _supabaseService.getExpenses(
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      debugPrint('Error loading expenses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(Expense expense) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newExpense = await _supabaseService.addExpense(expense);
      _expenses.add(newExpense);
      _expenses.sort((a, b) => b.date.compareTo(a.date));

      // Sync with Java backend
      try {
        await _javaBackendService.createExpense(newExpense);
      } catch (e) {
        debugPrint('Warning: Could not sync with backend: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateExpense(Expense expense) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.updateExpense(expense);
      final index = _expenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _expenses[index] = expense;
        _expenses.sort((a, b) => b.date.compareTo(a.date));
      }

      // Sync with Java backend
      try {
        await _javaBackendService.updateExpense(expense);
      } catch (e) {
        debugPrint('Warning: Could not sync with backend: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _supabaseService.deleteExpense(expenseId);
      _expenses.removeWhere((e) => e.id == expenseId);

      // Sync with Java backend
      try {
        await _javaBackendService.deleteExpense(expenseId);
      } catch (e) {
        debugPrint('Warning: Could not sync with backend: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Expense> getExpensesByCategory(String category) {
    return _expenses.where((e) => e.category == category && !e.isIncome).toList();
  }

  List<Expense> getRecentExpenses({int limit = 5}) {
    return _expenses.take(limit).toList();
  }
}