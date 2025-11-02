import 'package:flutter/material.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_segmented_control.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _selectedTab = 1;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegistration() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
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

                      // Segmented Control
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

                      // Name Field
                      CustomTextField(
                        label: 'Ім\'я',
                        placeholder: 'Ваше ім\'я',
                        controller: _nameController,
                      ),
                      const SizedBox(height: 16),

                      // Email Field
                      CustomTextField(
                        label: 'Email',
                        placeholder: 'example@email.com',
                        controller: _emailController,
                      ),
                      const SizedBox(height: 16),

                      // Password Field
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
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password Field
                      CustomTextField(
                        label: 'Підтвердіть пароль',
                        placeholder: 'Повторіть пароль',
                        isPassword: true,
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        onTogglePassword: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Registration Button
                      CustomButton(
                        text: 'Створити акаунт',
                        onPressed: _handleRegistration,
                        backgroundColor: const Color(0xFF030213),
                      ),
                    ],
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
