import 'package:email_validator/email_validator.dart';

class ValidationUtils {
  // Email Validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email обязателен';
    }

    if (!EmailValidator.validate(value)) {
      return 'Введите корректный email';
    }

    return null;
  }

  // Password Validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Пароль обязателен';
    }

    if (value.length < 8) {
      return 'Пароль должен содержать минимум 8 символов';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Пароль должен содержать хотя бы одну заглавную букву';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Пароль должен содержать хотя бы одну строчную букву';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Пароль должен содержать хотя бы одну цифру';
    }

    return null;
  }

  // Password Confirmation Validation
  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Подтвердите пароль';
    }

    if (value != password) {
      return 'Пароли не совпадают';
    }

    return null;
  }

  // Name Validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Имя обязательно';
    }

    if (value.length < 2) {
      return 'Имя должно содержать минимум 2 символа';
    }

    if (!RegExp(r'^[a-zA-Zа-яА-ЯёЁ\s]+$').hasMatch(value)) {
      return 'Имя может содержать только буквы';
    }

    return null;
  }

  // Amount Validation
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Сумма обязательна';
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Введите корректную сумму';
    }

    if (amount <= 0) {
      return 'Сумма должна быть больше 0';
    }

    if (amount > 1000000000) {
      return 'Сумма слишком большая';
    }

    return null;
  }

  // Title Validation
  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Название обязательно';
    }

    if (value.length < 3) {
      return 'Название должно содержать минимум 3 символа';
    }

    if (value.length > 100) {
      return 'Название слишком длинное (максимум 100 символов)';
    }

    return null;
  }
}

// Test Cases для валидации
class ValidationTestCases {
  static void runAllTests() {
    print('=== Running Validation Tests ===\n');

    _testEmailValidation();
    _testPasswordValidation();
    _testNameValidation();
    _testAmountValidation();

    print('\n=== All Tests Completed ===');
  }

  static void _testEmailValidation() {
    print('--- Email Validation Tests ---');

    // Valid emails
    assert(ValidationUtils.validateEmail('test@example.com') == null);
    assert(ValidationUtils.validateEmail('user.name@domain.co.uk') == null);
    assert(ValidationUtils.validateEmail('user+tag@example.com') == null);
    print('✓ Valid emails passed');

    // Invalid emails
    assert(ValidationUtils.validateEmail('') != null);
    assert(ValidationUtils.validateEmail('invalid.email') != null);
    assert(ValidationUtils.validateEmail('user@') != null);
    assert(ValidationUtils.validateEmail('@domain.com') != null);
    assert(ValidationUtils.validateEmail('user @domain.com') != null);
    print('✓ Invalid emails rejected');

    print('Email validation: PASSED\n');
  }

  static void _testPasswordValidation() {
    print('--- Password Validation Tests ---');

    // Valid passwords
    assert(ValidationUtils.validatePassword('Password123') == null);
    assert(ValidationUtils.validatePassword('MySecure1Pass') == null);
    print('✓ Valid passwords passed');

    // Invalid passwords
    assert(ValidationUtils.validatePassword('') != null);
    assert(ValidationUtils.validatePassword('short1A') != null); // Too short
    assert(ValidationUtils.validatePassword('password123') != null); // No uppercase
    assert(ValidationUtils.validatePassword('PASSWORD123') != null); // No lowercase
    assert(ValidationUtils.validatePassword('PasswordABC') != null); // No number
    print('✓ Invalid passwords rejected');

    print('Password validation: PASSED\n');
  }

  static void _testNameValidation() {
    print('--- Name Validation Tests ---');

    // Valid names
    assert(ValidationUtils.validateName('Иван') == null);
    assert(ValidationUtils.validateName('John Doe') == null);
    assert(ValidationUtils.validateName('Мария Петровна') == null);
    print('✓ Valid names passed');

    // Invalid names
    assert(ValidationUtils.validateName('') != null);
    assert(ValidationUtils.validateName('A') != null); // Too short
    assert(ValidationUtils.validateName('John123') != null); // Contains numbers
    assert(ValidationUtils.validateName('User@Name') != null); // Special chars
    print('✓ Invalid names rejected');

    print('Name validation: PASSED\n');
  }

  static void _testAmountValidation() {
    print('--- Amount Validation Tests ---');

    // Valid amounts
    assert(ValidationUtils.validateAmount('100') == null);
    assert(ValidationUtils.validateAmount('1500.50') == null);
    assert(ValidationUtils.validateAmount('0.01') == null);
    print('✓ Valid amounts passed');

    // Invalid amounts
    assert(ValidationUtils.validateAmount('') != null);
    assert(ValidationUtils.validateAmount('0') != null); // Zero
    assert(ValidationUtils.validateAmount('-100') != null); // Negative
    assert(ValidationUtils.validateAmount('abc') != null); // Not a number
    assert(ValidationUtils.validateAmount('2000000000') != null); // Too large
    print('✓ Invalid amounts rejected');

    print('Amount validation: PASSED\n');
  }
}