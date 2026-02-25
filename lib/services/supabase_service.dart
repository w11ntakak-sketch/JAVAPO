import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/constants.dart';
import '../models/user.dart' as app_user;
import '../models/expense.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  late final SupabaseClient _client;

  SupabaseClient get client => _client;

  Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  // Authentication Methods
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      // Create user profile in custom table
      if (response.user != null) {
        await _client.from('users').insert({
          'id': response.user!.id,
          'email': email,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<AuthResponse> signIn(String email, String password) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // User Profile Methods
  Future<app_user.User?> getUserProfile() async {
    final userId = currentUser?.id;
    if (userId == null) return null;

    final response = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .single();

    return app_user.User.fromJson(response);
  }

  Future<void> updateUserProfile(app_user.User user) async {
    await _client.from('users').update(user.toJson()).eq('id', user.id);
  }

  // Expense Methods
  Future<List<Expense>> getExpenses({DateTime? startDate, DateTime? endDate}) async {
    final userId = currentUser?.id;
    if (userId == null) return [];

    var query = _client.from('expenses').select().eq('user_id', userId);

    if (startDate != null) {
      query = query.gte('date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('date', endDate.toIso8601String());
    }

    final response = await query.order('date', ascending: false);
    return (response as List).map((e) => Expense.fromJson(e)).toList();
  }

  Future<Expense> addExpense(Expense expense) async {
    final expenseData = expense.toJson();

    // Генерируем уникальный ID если пустой
    if (expenseData['id'] == null || expenseData['id'] == '') {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final random = (timestamp * 1000).hashCode.abs();
      expenseData['id'] = '$timestamp-$random';
    }

    final response = await _client
        .from('expenses')
        .insert(expenseData)
        .select()
        .single();

    return Expense.fromJson(response);
  }

  Future<void> updateExpense(Expense expense) async {
    await _client.from('expenses').update(expense.toJson()).eq('id', expense.id);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _client.from('expenses').delete().eq('id', expenseId);
  }

  // Analytics Methods
  Future<Map<String, double>> getCategoryTotals({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final expenses = await getExpenses(startDate: startDate, endDate: endDate);
    final Map<String, double> categoryTotals = {};

    for (var expense in expenses) {
      if (!expense.isIncome) {
        categoryTotals[expense.category] =
            (categoryTotals[expense.category] ?? 0) + expense.amount;
      }
    }

    return categoryTotals;
  }

  Future<double> getTotalIncome({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final expenses = await getExpenses(startDate: startDate, endDate: endDate);
    return expenses
        .where((e) => e.isIncome)
        .fold<double>(0, (sum, e) => sum + e.amount);
  }

  Future<double> getTotalExpenses({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final expenses = await getExpenses(startDate: startDate, endDate: endDate);
    return expenses
        .where((e) => !e.isIncome)
        .fold<double>(0, (sum, e) => sum + e.amount);
  }
}