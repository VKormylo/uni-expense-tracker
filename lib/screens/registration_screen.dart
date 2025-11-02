import 'package:flutter/material.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_segmented_control.dart';
import '../services/auth_service.dart';
import '../services/analytics_service.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  int _selectedTab = 1;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logScreenView(screenName: 'registration_screen');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Будь ласка, введіть ім\'я';
    }
    if (value.trim().length < 2) {
      return 'Ім\'я повинно містити мінімум 2 символи';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Будь ласка, введіть email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Будь ласка, введіть правильний формат email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Будь ласка, введіть пароль';
    }
    if (value.length < 6) {
      return 'Пароль повинен містити мінімум 6 символів';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Будь ласка, підтвердіть пароль';
    }
    if (value != _passwordController.text) {
      return 'Паролі не співпадають';
    }
    return null;
  }

  Future<void> _handleRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Update display name if provided
      if (_nameController.text.trim().isNotEmpty) {
        await AuthService.updateDisplayName(_nameController.text.trim());
      }

      await AnalyticsService.logRegistration(signUpMethod: 'email');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Реєстрація успішна! Вітаємо!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 60),

                // App Logo and Title
                const AppLogo(size: 64, imagePath: 'assets/images/logo.png'),
                const SizedBox(height: 24),

                const Text(
                  'ExpenseTracker',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF101828),
                    height: 32 / 24,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Керуйте своїми фінансами просто',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),

                const SizedBox(height: 60),

                // Registration Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 25,
                        spreadRadius: -5,
                        offset: Offset(0, 20),
                      ),
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 10,
                        spreadRadius: -6,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Вітаємо',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            color: Colors.black87,
                            height: 32 / 24,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          'Увійдіть в акаунт або створіть новий',
                          style: TextStyle(
                            fontSize: 16,
                            color: const Color(0xFF717182),
                            height: 24 / 16,
                          ),
                        ),
                        const SizedBox(height: 24),

                        CustomSegmentedControl(
                          options: const ['Увійти', 'Реєстрація'],
                          selectedIndex: _selectedTab,
                          onChanged: (index) {
                            setState(() {
                              _selectedTab = index;
                            });
                            if (index == 0) {
                              _navigateToLogin();
                            }
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'Ім\'я',
                          placeholder: 'Ваше ім\'я',
                          controller: _nameController,
                          validator: _validateName,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'Email',
                          placeholder: 'example@email.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'Пароль',
                          placeholder: 'Створіть пароль',
                          isPassword: true,
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onTogglePassword: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          label: 'Підтвердіть пароль',
                          placeholder: 'Повторіть пароль',
                          isPassword: true,
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          onTogglePassword: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                          validator: _validateConfirmPassword,
                        ),
                        const SizedBox(height: 16),

                        // Registration Button
                        _isLoading
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : CustomButton(
                                text: 'Створити акаунт',
                                onPressed: _handleRegistration,
                                backgroundColor: const Color(0xFF030213),
                              ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
