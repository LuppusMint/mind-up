import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../themes/app_theme.dart';

class ApplyAsTutorScreen extends StatefulWidget {
  const ApplyAsTutorScreen({super.key});

  @override
  State<ApplyAsTutorScreen> createState() => _ApplyAsTutorScreenState();
}

class _ApplyAsTutorScreenState extends State<ApplyAsTutorScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _majorController = TextEditingController();
  final _bioController = TextEditingController();
  final _subjectSearchController = TextEditingController();

  String _selectedYear = 'Year 1';
  final List<String> _years = [
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
    'Graduate',
  ];

  final List<String> _selectedSubjects = [
    'Calculus III',
    'Data Structures',
    'Physics I',
  ];
  final List<String> _availableSubjects = [
    'Calculus III',
    'Data Structures',
    'Physics I',
    'Linear Algebra',
    'Chemistry',
    'Biology',
    'English',
    'History',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill with current user data if available
    final user = AuthService.currentUser;
    if (user != null) {
      _fullNameController.text = user.fullName;
      _emailController.text = user.email;
      _majorController.text = user.major ?? '';
    }
  }

  void _addSubject(String subject) {
    if (!_selectedSubjects.contains(subject)) {
      setState(() {
        _selectedSubjects.add(subject);
      });
    }
  }

  void _removeSubject(String subject) {
    setState(() {
      _selectedSubjects.remove(subject);
    });
  }

  void _submitApplication() {
    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.yellow.withValues(alpha: 30),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppTheme.yellow,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Application Submitted!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your application is under review. We\'ll notify you within 3-5 business days.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.mediumGray),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.yellow,
                  foregroundColor: AppTheme.darkNavy,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Got it',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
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
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D3655),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios,
                          color: AppTheme.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Apply as a Peer Tutor',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Share your knowledge with the community',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.mediumGray,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Form
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Personal Information Section
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Full Name
                    _buildLabel('Full Name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _fullNameController,
                      hintText: 'Enter your full name',
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: 20),
                    // University Email
                    _buildLabel('University Email'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _emailController,
                      hintText: 'name@university.edu',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    // Major and Year Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Major'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                controller: _majorController,
                                hintText: 'e.g. CS',
                                prefixIcon: Icons.school_outlined,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Year'),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.white,
                                  borderRadius: BorderRadius.circular(12),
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
                                    items: _years.map<DropdownMenuItem<String>>(
                                      (String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(value),
                                        );
                                      },
                                    ).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    // Divider
                    const Divider(color: AppTheme.lightGray),
                    const SizedBox(height: 32),
                    // Expertise Section
                    const Text(
                      'Expertise',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Subjects
                    _buildLabel('Subjects You Can Teach'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _subjectSearchController,
                      hintText: 'Search subjects (Math, Physics...)',
                      prefixIcon: Icons.search,
                      onChanged: (value) {
                        // Filter logic could go here
                      },
                    ),
                    const SizedBox(height: 16),
                    // Selected Subjects Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedSubjects.map((subject) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF8E8),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppTheme.yellow.withValues(alpha: 50),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                subject,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => _removeSubject(subject),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    // Upload Transcript
                    _buildLabel('Upload Transcript (PDF)'),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.mediumGray.withValues(alpha: 50),
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 40,
                            color: AppTheme.mediumGray,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Click to upload or drag & drop',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.mediumGray,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'MAXIMUM FILE SIZE: 5MB',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.mediumGray.withValues(alpha: 150),
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Bio
                    _buildLabel('Bio / Tutoring Experience'),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.lightGray),
                      ),
                      child: TextField(
                        controller: _bioController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText:
                              'Tell us about your previous tutoring experience or why you want to help others...',
                          hintStyle: TextStyle(color: AppTheme.mediumGray),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _submitApplication,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.yellow,
                          foregroundColor: AppTheme.darkNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Submit Application',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.send),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Terms
                    const Center(
                      child: Text(
                        'By submitting, you agree to the Peer-Tutor Code of Conduct and University Verification Privacy Policy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mediumGray,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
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
        color: AppTheme.darkNavy,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.lightGray),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: AppTheme.mediumGray),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: AppTheme.mediumGray)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
        ),
      ),
    );
  }
}
