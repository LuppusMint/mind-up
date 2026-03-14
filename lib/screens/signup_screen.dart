import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import 'login_screen.dart';
import 'student_main_screen.dart';
import 'teacher_main_screen.dart';
import 'terms_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _majorController = TextEditingController();
  final _passwordController = TextEditingController();
  final _bioController = TextEditingController();
  final _hourlyRateController = TextEditingController(text: '25');

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _acceptedTerms = false;
  UserType _selectedUserType = UserType.student;
  String? _errorMessage;
  String _selectedYear = 'Year 1';
  final List<String> _years = [
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
    'Graduate',
  ];

  Future<void> _signUp() async {
    if (!_acceptedTerms) {
      setState(() {
        _errorMessage = 'Please accept the Terms and Conditions';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final major = _majorController.text.trim();

    if (fullName.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Please fill in all required fields';
      });
      return;
    }

    // Validar campos adicionales para profesores
    if (_selectedUserType == UserType.teacher) {
      if (major.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Major is required for teachers';
        });
        return;
      }
    }

    final hourlyRate = double.tryParse(_hourlyRateController.text) ?? 25.0;

    final user = await UserService.instance.register(
      fullName: fullName,
      email: email,
      password: password,
      userType: _selectedUserType,
      major: major.isNotEmpty ? major : null,
      year: _selectedYear,
    );

    // Si es profesor, actualizar bio y hourly rate
    if (user != null && _selectedUserType == UserType.teacher) {
      final updatedUser = user.copyWith(
        bio: _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : null,
        hourlyRate: hourlyRate,
      );
      await UserService.instance.updateUser(updatedUser);
    }

    setState(() {
      _isLoading = false;
    });

    if (user != null) {
      if (mounted) {
        if (user.isStudent) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const StudentMainScreen()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const TeacherMainScreen()),
            (route) => false,
          );
        }
      }
    } else {
      setState(() {
        _errorMessage = 'Email already exists';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                decoration: const BoxDecoration(
                  color: AppTheme.darkNavy,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_ios,
                            color: AppTheme.white,
                            size: 18,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Back',
                            style: TextStyle(
                              color: AppTheme.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Join our community today',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.mediumGray,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Selector de tipo de usuario
                    Row(
                      children: [
                        Expanded(
                          child: _buildUserTypeOption(
                            title: 'Student',
                            icon: Icons.school,
                            isSelected: _selectedUserType == UserType.student,
                            onTap: () => setState(
                              () => _selectedUserType = UserType.student,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildUserTypeOption(
                            title: 'Teacher',
                            icon: Icons.person,
                            isSelected: _selectedUserType == UserType.teacher,
                            onTap: () => setState(
                              () => _selectedUserType = UserType.teacher,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Campos comunes
                    _buildLabel('FULL NAME *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _fullNameController,
                      hintText: 'John Doe',
                    ),
                    const SizedBox(height: 20),

                    _buildLabel('UNIVERSITY EMAIL *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'john.doe@university.edu',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),

                    _buildLabel('PASSWORD *'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _passwordController,
                      hintText: '••••••••',
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppTheme.mediumGray,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    _buildLabel('YEAR *'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.lightGray),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedYear,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          style: const TextStyle(
                            color: AppTheme.darkNavy,
                            fontSize: 16,
                          ),
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedYear = newValue!;
                            });
                          },
                          items: _years.map<DropdownMenuItem<String>>((
                            String value,
                          ) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Campo Major (requerido para profesores, opcional para estudiantes)
                    _buildLabel(
                      _selectedUserType == UserType.teacher
                          ? 'MAJOR *'
                          : 'MAJOR',
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _majorController,
                      hintText: 'e.g., Computer Science, Mathematics',
                    ),

                    // Campos adicionales solo para profesores
                    if (_selectedUserType == UserType.teacher) ...[
                      const SizedBox(height: 20),
                      _buildLabel('BIO / EXPERIENCE'),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.lightGray),
                        ),
                        child: TextField(
                          controller: _bioController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText:
                                'Tell us about your teaching experience...',
                            hintStyle: TextStyle(color: AppTheme.mediumGray),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildLabel('HOURLY RATE (\$)'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _hourlyRateController,
                        hintText: '25',
                        keyboardType: TextInputType.number,
                      ),
                    ],

                    const SizedBox(height: 20),
                    // Terms checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _acceptedTerms,
                          onChanged: (value) =>
                              setState(() => _acceptedTerms = value ?? false),
                          activeColor: AppTheme.yellow,
                          checkColor: AppTheme.darkNavy,
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TermsScreen(),
                                ),
                              );
                              if (result == true) {
                                setState(() => _acceptedTerms = true);
                              }
                            },
                            child: RichText(
                              text: TextSpan(
                                text: 'I agree to the ',
                                style: TextStyle(
                                  color: AppTheme.darkGray,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms and Conditions',
                                    style: TextStyle(
                                      color: AppTheme.yellow,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.yellow,
                          foregroundColor: AppTheme.darkNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.darkNavy,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      ),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            color: AppTheme.mediumGray,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Log in',
                              style: TextStyle(
                                color: AppTheme.darkNavy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserTypeOption({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.yellow : AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.yellow : AppTheme.lightGray,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.darkNavy : AppTheme.mediumGray,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? AppTheme.darkNavy : AppTheme.mediumGray,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.mediumGray,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.lightGray),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: AppTheme.mediumGray),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
