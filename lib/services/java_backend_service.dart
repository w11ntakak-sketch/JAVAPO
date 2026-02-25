import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/expense.dart';
import '../models/user.dart';

class JavaBackendService {
  static final JavaBackendService _instance = JavaBackendService._internal();
  factory JavaBackendService() => _instance;
  JavaBackendService._internal();

  String? _authToken;

  void setAuthToken(String token) {
    _authToken = token;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // User Management
  Future<Map<String, dynamic>> syncUserData(User user) async {
    final url = Uri.parse('${AppConstants.javaBackendUrl}${AppConstants.profileEndpoint}/sync');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to sync user data: ${response.body}');
    }
  }

  // Expense Management
  Future<List<Expense>> fetchExpensesFromBackend(String userId) async {
    final url = Uri.parse(
        '${AppConstants.javaBackendUrl}${AppConstants.expensesEndpoint}?userId=$userId');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Expense.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch expenses: ${response.body}');
    }
  }

  Future<Expense> createExpense(Expense expense) async {
    final url = Uri.parse('${AppConstants.javaBackendUrl}${AppConstants.expensesEndpoint}');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 201) {
      return Expense.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create expense: ${response.body}');
    }
  }

  Future<void> updateExpense(Expense expense) async {
    final url = Uri.parse(
        '${AppConstants.javaBackendUrl}${AppConstants.expensesEndpoint}/${expense.id}');
    final response = await http.put(
      url,
      headers: _headers,
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update expense: ${response.body}');
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    final url = Uri.parse(
        '${AppConstants.javaBackendUrl}${AppConstants.expensesEndpoint}/$expenseId');
    final response = await http.delete(url, headers: _headers);

    if (response.statusCode != 204) {
      throw Exception('Failed to delete expense: ${response.body}');
    }
  }

  // Analytics
  Future<Map<String, dynamic>> getExpenseAnalytics(
      String userId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final url = Uri.parse(
        '${AppConstants.javaBackendUrl}${AppConstants.expensesEndpoint}/analytics?userId=$userId&startDate=${startDate.toIso8601String()}&endDate=${endDate.toIso8601String()}');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch analytics: ${response.body}');
    }
  }

  // Categories
  Future<List<String>> getCategories() async {
    final url = Uri.parse('${AppConstants.javaBackendUrl}${AppConstants.categoriesEndpoint}');
    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e.toString()).toList();
    } else {
      throw Exception('Failed to fetch categories: ${response.body}');
    }
  }

  // Health Check
  Future<bool> checkBackendHealth() async {
    try {
      final url = Uri.parse('${AppConstants.javaBackendUrl}/health');
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}