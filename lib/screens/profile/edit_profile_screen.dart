import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../models/user.dart';
import '../../widgets/animated_button.dart';

class EditProfileScreen extends StatefulWidget {
  final String field; // 'name', 'currency', 'budget'
  final String currentValue;

  const EditProfileScreen({
    super.key,
    required this.field,
    required this.currentValue,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  String? _selectedCurrency;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  final List<String> _currencies = [
    'KZT',
    'USD',
    'EUR',
    'RUB',
    'GBP',
    'CNY',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
    _selectedCurrency = widget.field == 'currency' ? widget.currentValue : null;

    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animController.dispose();
    super.dispose();
  }

  String _getTitle() {
    switch (widget.field) {
      case 'name':
        return 'Изменить имя';
      case 'currency':
        return 'Изменить валюту';
      case 'budget':
        return 'Месячный бюджет';
      default:
        return 'Редактировать';
    }
  }

  IconData _getIcon() {
    switch (widget.field) {
      case 'name':
        return Icons.person_rounded;
      case 'currency':
        return Icons.monetization_on_rounded;
      case 'budget':
        return Icons.savings_rounded;
      default:
        return Icons.edit_rounded;
    }
  }

  Future<void> _handleSave() async {
    if (widget.field != 'currency' && _controller.text.trim().isEmpty) {
      _showError('Поле не может быть пустым');
      return;
    }

    if (widget.field == 'budget') {
      final budget = double.tryParse(_controller.text);
      if (budget == null || budget < 0) {
        _showError('Введите корректную сумму');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.currentUser;

      if (currentUser == null) return;

      User updatedUser;
      switch (widget.field) {
        case 'name':
          updatedUser = User(
            id: currentUser.id,
            email: currentUser.email,
            name: _controller.text.trim(),
            createdAt: currentUser.createdAt,
            photoUrl: currentUser.photoUrl,
            updatedAt: DateTime.now(),
            currency: currentUser.currency,
            monthlyBudget: currentUser.monthlyBudget,
          );
          break;
        case 'currency':
          updatedUser = User(
            id: currentUser.id,
            email: currentUser.email,
            name: currentUser.name,
            createdAt: currentUser.createdAt,
            photoUrl: currentUser.photoUrl,
            updatedAt: DateTime.now(),
            currency: _selectedCurrency ?? 'KZT',
            monthlyBudget: currentUser.monthlyBudget,
          );
          break;
        case 'budget':
          updatedUser = User(
            id: currentUser.id,
            email: currentUser.email,
            name: currentUser.name,
            createdAt: currentUser.createdAt,
            photoUrl: currentUser.photoUrl,
            updatedAt: DateTime.now(),
            currency: currentUser.currency,
            monthlyBudget: double.parse(_controller.text),
          );
          break;
        default:
          return;
      }

      await authProvider.updateProfile(updatedUser);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 12),
                Text('Изменения сохранены!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _showError('Ошибка сохранения: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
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
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7C5CFC), Color(0xFF00D9C0)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(_getIcon(), color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        _getTitle(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.darkBackground,
                    borderRadius:
                    BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),

                          if (widget.field == 'currency')
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: _currencies.map((currency) {
                                    final isSelected = _selectedCurrency == currency;
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: GestureDetector(
                                        onTap: () => setState(
                                                () => _selectedCurrency = currency),
                                        child: Container(
                                          padding: const EdgeInsets.all(18),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primary.withOpacity(0.15)
                                                : AppColors.darkSurface,
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.darkSurface3,
                                              width: isSelected ? 2 : 1,
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  gradient: isSelected
                                                      ? const LinearGradient(
                                                    colors: [
                                                      Color(0xFF7C5CFC),
                                                      Color(0xFF00D9C0)
                                                    ],
                                                  )
                                                      : null,
                                                  color: isSelected
                                                      ? null
                                                      : AppColors.darkSurface2,
                                                  borderRadius:
                                                  BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  Icons.currency_exchange_rounded,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : AppColors.darkTextSecondary,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Text(
                                                _getCurrencyName(currency),
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.w500,
                                                  color: isSelected
                                                      ? AppColors.primary
                                                      : AppColors.darkTextPrimary,
                                                ),
                                              ),
                                              const Spacer(),
                                              if (isSelected)
                                                const Icon(
                                                  Icons.check_circle_rounded,
                                                  color: AppColors.primary,
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            )

                          else
                            TextFormField(
                              controller: _controller,
                              keyboardType: widget.field == 'budget'
                                  ? TextInputType.number
                                  : TextInputType.text,
                              style: const TextStyle(
                                color: AppColors.darkTextPrimary,
                                fontSize: 16,
                              ),
                              decoration: InputDecoration(
                                hintText: widget.field == 'budget'
                                    ? 'Введите сумму'
                                    : 'Введите значение',
                                hintStyle: const TextStyle(
                                  color: AppColors.darkTextSecondary,
                                ),
                                filled: true,
                                fillColor: AppColors.darkSurface2,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.darkSurface3,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.all(20),
                              ),
                            ),

                          const SizedBox(height: 32),

                          // Save Button
                          AnimatedButton(
                            text: 'Сохранить',
                            icon: Icons.check_rounded,
                            onPressed: _isLoading ? null : _handleSave,
                            isLoading: _isLoading,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7C5CFC), Color(0xFF00D9C0)],
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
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

  String _getCurrencyName(String code) {
    const names = {
      'KZT': '🇰🇿 Тенге (KZT)',
      'USD': '🇺🇸 Доллар США (USD)',
      'EUR': '🇪🇺 Евро (EUR)',
      'RUB': '🇷🇺 Рубль (RUB)',
      'GBP': '🇬🇧 Фунт (GBP)',
      'CNY': '🇨🇳 Юань (CNY)',
    };
    return names[code] ?? code;
  }
}