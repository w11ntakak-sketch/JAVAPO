import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../models/expense.dart';
import '../../utils/validation_utils.dart';
import '../../widgets/animated_button.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isIncome = false;
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> _categories = [
    'Еда',
    'Транспорт',
    'Покупки',
    'Здоровье',
    'Развлечения',
    'Коммунальные',
    'Образование',
    'Другое',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text('Заполните все обязательные поля'),
            ],
          ),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final expense = Expense(
        id: '',
        userId: authProvider.currentUser?.id ?? '',
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text),
        category: _selectedCategory!,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        createdAt: DateTime.now(),
        isIncome: _isIncome,
      );

      await context.read<ExpenseProvider>().addExpense(expense);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Text(_isIncome ? 'Доход добавлен!' : 'Расход добавлен!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Ошибка: $e')),
              ],
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.darkSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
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
                child: Container(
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
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Добавить',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Form
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Income/Expense Toggle
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTypeButton(
                                      'Расход',
                                      !_isIncome,
                                      const LinearGradient(
                                        colors: [Color(0xFFEF4444), Color(0xFFFF6B6B)],
                                      ),
                                          () => setState(() => _isIncome = false),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildTypeButton(
                                      'Доход',
                                      _isIncome,
                                      const LinearGradient(
                                        colors: [Color(0xFF10B981), Color(0xFF34D399)],
                                      ),
                                          () => setState(() => _isIncome = true),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Title
                              _buildLabel('Название'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _titleController,
                                validator: (v) =>
                                v == null || v.isEmpty ? 'Введите название' : null,
                                style: const TextStyle(color: AppColors.darkTextPrimary),
                                decoration: _buildInputDecoration('Например: Покупка продуктов'),
                              ),

                              const SizedBox(height: 20),

                              // Amount
                              _buildLabel('Сумма'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Введите сумму';
                                  if (double.tryParse(v) == null) {
                                    return 'Введите корректное число';
                                  }
                                  return null;
                                },
                                style: const TextStyle(color: AppColors.darkTextPrimary),
                                decoration: _buildInputDecoration('0.00'),
                              ),

                              const SizedBox(height: 20),

                              // Category
                              _buildLabel('Категория'),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.darkSurface2,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _selectedCategory == null
                                        ? AppColors.darkSurface3
                                        : AppColors.primary,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedCategory,
                                    hint: const Text(
                                      'Выберите категорию',
                                      style: TextStyle(
                                        color: AppColors.darkTextSecondary,
                                      ),
                                    ),
                                    isExpanded: true,
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                                        color: AppColors.primary),
                                    dropdownColor: AppColors.darkSurface2,
                                    items: _categories.map((category) {
                                      return DropdownMenuItem(
                                        value: category,
                                        child: Row(
                                          children: [
                                            Icon(_getCategoryIcon(category),
                                                color: _getCategoryColor(category),
                                                size: 20),
                                            const SizedBox(width: 12),
                                            Text(
                                              category,
                                              style: const TextStyle(
                                                color: AppColors.darkTextPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) =>
                                        setState(() => _selectedCategory = value),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Date
                              _buildLabel('Дата'),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: _selectDate,
                                child: Container(
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: AppColors.darkSurface2,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.darkSurface3),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.calendar_today_rounded,
                                          color: AppColors.primary, size: 20),
                                      const SizedBox(width: 12),
                                      Text(
                                        DateFormat('dd MMMM yyyy', 'ru')
                                            .format(_selectedDate),
                                        style: const TextStyle(
                                          color: AppColors.darkTextPrimary,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Description
                              _buildLabel('Описание (необязательно)'),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _descriptionController,
                                maxLines: 4,
                                style: const TextStyle(color: AppColors.darkTextPrimary),
                                decoration: _buildInputDecoration(
                                  'Дополнительная информация...',
                                ),
                              ),

                              const SizedBox(height: 32),

                              // Submit Button
                              AnimatedButton(
                                text: _isIncome ? 'Добавить доход' : 'Добавить расход',
                                icon: Icons.add_rounded,
                                onPressed: _isLoading ? null : _handleSubmit,
                                isLoading: _isLoading,
                                gradient: _isIncome
                                    ? const LinearGradient(
                                  colors: [Color(0xFF10B981), Color(0xFF34D399)],
                                )
                                    : const LinearGradient(
                                  colors: [Color(0xFF7C5CFC), Color(0xFF5A3DD8)],
                                ),
                              ),

                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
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

  Widget _buildTypeButton(
      String label, bool isSelected, Gradient gradient, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? gradient : null,
          color: isSelected ? null : AppColors.darkSurface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.darkSurface3,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: (label == 'Доход'
                  ? AppColors.success
                  : AppColors.error)
                  .withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.darkTextSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.darkTextSecondary,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.darkTextSecondary),
      filled: true,
      fillColor: AppColors.darkSurface2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.darkSurface3),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.darkSurface3),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    );
  }

  Color _getCategoryColor(String category) {
    const map = {
      'Еда': AppColors.foodColor,
      'Транспорт': AppColors.transportColor,
      'Покупки': AppColors.shoppingColor,
      'Здоровье': AppColors.healthColor,
      'Развлечения': AppColors.entertainmentColor,
      'Коммунальные': AppColors.utilitiesColor,
      'Образование': AppColors.educationColor,
    };
    return map[category] ?? AppColors.otherColor;
  }

  IconData _getCategoryIcon(String category) {
    const map = {
      'Еда': Icons.restaurant_rounded,
      'Транспорт': Icons.directions_car_rounded,
      'Покупки': Icons.shopping_bag_rounded,
      'Здоровье': Icons.favorite_rounded,
      'Развлечения': Icons.sports_esports_rounded,
      'Коммунальные': Icons.home_rounded,
      'Образование': Icons.school_rounded,
    };
    return map[category] ?? Icons.category_rounded;
  }
}