import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_colors.dart';
import '../../services/admin_service.dart';

class AdminLogsScreen extends StatefulWidget {
  const AdminLogsScreen({super.key});

  @override
  State<AdminLogsScreen> createState() => _AdminLogsScreenState();
}

class _AdminLogsScreenState extends State<AdminLogsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  final AdminService _adminService = AdminService();

  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
    _loadLogs();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    try {
      final logs = await _adminService.getAdminLogs(limit: 200);
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка загрузки: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _getActionEmoji(String action) {
    switch (action) {
      case 'block':
        return '🔒';
      case 'unblock':
        return '🔓';
      case 'delete':
        return '🗑️';
      case 'update_finances':
        return '💰';
      case 'view_users':
        return '👁️';
      default:
        return '📝';
    }
  }

  String _getActionText(String action) {
    switch (action) {
      case 'block':
        return 'Заблокировал';
      case 'unblock':
        return 'Разблокировал';
      case 'delete':
        return 'Удалил';
      case 'update_finances':
        return 'Изменил финансы';
      case 'view_users':
        return 'Просмотрел список';
      default:
        return action;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'block':
        return AppColors.warning;
      case 'unblock':
        return AppColors.success;
      case 'delete':
        return AppColors.error;
      case 'update_finances':
        return AppColors.info;
      case 'view_users':
        return AppColors.darkTextSecondary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0E17), Color(0xFF1A1A2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurface2,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.history_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Журнал действий',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_logs.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Logs List
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius:
                    BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _logs.isEmpty
                      ? const Center(
                    child: Text(
                      'Логов пока нет',
                      style: TextStyle(
                          color: AppColors.darkTextSecondary),
                    ),
                  )
                      : RefreshIndicator(
                    onRefresh: _loadLogs,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        final action = log['action'] ?? '';
                        final createdAt = log['created_at'] != null
                            ? DateTime.parse(log['created_at'])
                            : DateTime.now();
                        final details = log['details'] as Map<String, dynamic>?;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.darkSurface,
                              borderRadius:
                              BorderRadius.circular(16),
                              border: Border.all(
                                color: _getActionColor(action)
                                    .withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: _getActionColor(
                                            action)
                                            .withOpacity(0.15),
                                        borderRadius:
                                        BorderRadius.circular(
                                            10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          _getActionEmoji(action),
                                          style: const TextStyle(
                                              fontSize: 18),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        children: [
                                          Text(
                                            _getActionText(action),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight:
                                              FontWeight.bold,
                                              color:
                                              _getActionColor(
                                                  action),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            log['admin_email'] ??
                                                '',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      DateFormat('dd.MM HH:mm')
                                          .format(createdAt),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors
                                            .darkTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                if (log['target_user_email'] !=
                                    null) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding:
                                    const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkSurface2,
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                            Icons.person_outline,
                                            size: 16,
                                            color: AppColors
                                                .darkTextSecondary),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            log['target_user_email'],
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors
                                                  .darkTextPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (details != null &&
                                    details.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding:
                                    const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.darkSurface2,
                                      borderRadius:
                                      BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        if (details['user_name'] !=
                                            null)
                                          Text(
                                            'Имя: ${details['user_name']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                        if (details[
                                        'old_currency'] !=
                                            null)
                                          Text(
                                            'Валюта: ${details['old_currency']} → ${details['new_currency']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                        if (details['old_budget'] !=
                                            null)
                                          Text(
                                            'Бюджет: ${details['old_budget']} → ${details['new_budget']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                        if (details[
                                        'deleted_expenses_count'] !=
                                            null)
                                          Text(
                                            'Удалено транзакций: ${details['deleted_expenses_count']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                        if (details['count'] != null)
                                          Text(
                                            'Пользователей: ${details['count']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors
                                                  .darkTextSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}