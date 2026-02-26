import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app_user;

class AdminService {
  final SupabaseClient _client = Supabase.instance.client;

  // Список админов (email)
  static const List<String> adminEmails = [
    'qwsxillhellsing@gmail.com',
  ];

  // Проверка является ли пользователь админом
  bool isAdmin(String? email) {
    if (email == null) return false;
    return adminEmails.contains(email.toLowerCase());
  }

  // Логирование действий админа
  Future<void> _logAction({
    required String action,
    String? targetUserId,
    String? targetUserEmail,
    Map<String, dynamic>? details,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) return;

      await _client.from('admin_logs').insert({
        'admin_id': currentUser.id,
        'admin_email': currentUser.email,
        'action': action,
        'target_user_id': targetUserId,
        'target_user_email': targetUserEmail,
        'details': details,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Ошибки логирования не должны останавливать выполнение
      print('Ошибка логирования: $e');
    }
  }

  // Получить все логи
  Future<List<Map<String, dynamic>>> getAdminLogs({int limit = 100}) async {
    try {
      final response = await _client
          .from('admin_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Ошибка загрузки логов: $e');
    }
  }

  // Получить всех пользователей
  Future<List<app_user.User>> getAllUsers() async {
    try {
      final response = await _client
          .from('users')
          .select()
          .order('created_at', ascending: false);

      // Логируем просмотр списка пользователей
      await _logAction(
        action: 'view_users',
        details: {'count': response.length},
      );

      return (response as List).map((json) => app_user.User.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Ошибка загрузки пользователей: $e');
    }
  }

  // Заблокировать пользователя
  Future<void> blockUser(String userId) async {
    try {
      // Получаем данные пользователя для лога
      final userData = await _client.from('users').select().eq('id', userId).single();

      await _client.from('users').update({
        'is_blocked': true,
        'blocked_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      // Логируем блокировку
      await _logAction(
        action: 'block',
        targetUserId: userId,
        targetUserEmail: userData['email'],
        details: {
          'user_name': userData['name'],
          'reason': 'Заблокирован администратором',
        },
      );
    } catch (e) {
      throw Exception('Ошибка блокировки: $e');
    }
  }

  // Разблокировать пользователя
  Future<void> unblockUser(String userId) async {
    try {
      // Получаем данные пользователя для лога
      final userData = await _client.from('users').select().eq('id', userId).single();

      await _client.from('users').update({
        'is_blocked': false,
        'blocked_at': null,
      }).eq('id', userId);

      // Логируем разблокировку
      await _logAction(
        action: 'unblock',
        targetUserId: userId,
        targetUserEmail: userData['email'],
        details: {
          'user_name': userData['name'],
        },
      );
    } catch (e) {
      throw Exception('Ошибка разблокировки: $e');
    }
  }

  // Удалить пользователя
  Future<void> deleteUser(String userId) async {
    try {
      // Получаем данные пользователя для лога
      final userData = await _client.from('users').select().eq('id', userId).single();

      // Подсчитываем количество транзакций
      final expensesData = await _client.from('expenses').select().eq('user_id', userId);

      // Удаляем все расходы пользователя
      await _client.from('expenses').delete().eq('user_id', userId);

      // Удаляем самого пользователя
      await _client.from('users').delete().eq('id', userId);

      // Логируем удаление
      await _logAction(
        action: 'delete',
        targetUserId: userId,
        targetUserEmail: userData['email'],
        details: {
          'user_name': userData['name'],
          'deleted_expenses_count': expensesData.length,
          'user_data': userData,
        },
      );
    } catch (e) {
      throw Exception('Ошибка удаления: $e');
    }
  }

  // Изменить финансовые данные пользователя
  Future<void> updateUserFinances(
      String userId,
      String currency,
      double monthlyBudget,
      ) async {
    try {
      // Получаем старые данные для лога
      final oldData = await _client.from('users').select().eq('id', userId).single();

      await _client.from('users').update({
        'currency': currency,
        'monthly_budget': monthlyBudget,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      // Логируем изменение
      await _logAction(
        action: 'update_finances',
        targetUserId: userId,
        targetUserEmail: oldData['email'],
        details: {
          'user_name': oldData['name'],
          'old_currency': oldData['currency'],
          'new_currency': currency,
          'old_budget': oldData['monthly_budget'],
          'new_budget': monthlyBudget,
        },
      );
    } catch (e) {
      throw Exception('Ошибка обновления: $e');
    }
  }

  // Получить статистику пользователя
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      final expenses = await _client
          .from('expenses')
          .select()
          .eq('user_id', userId);

      double totalExpenses = 0;
      double totalIncome = 0;

      for (var expense in expenses) {
        if (expense['is_income'] == true) {
          totalIncome += (expense['amount'] as num).toDouble();
        } else {
          totalExpenses += (expense['amount'] as num).toDouble();
        }
      }

      return {
        'total_expenses': totalExpenses,
        'total_income': totalIncome,
        'balance': totalIncome - totalExpenses,
        'transaction_count': expenses.length,
      };
    } catch (e) {
      throw Exception('Ошибка получения статистики: $e');
    }
  }
}