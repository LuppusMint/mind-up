import 'dart:io';
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import '../services/review_service.dart';
import '../themes/app_theme.dart';
import 'book_session_screen.dart';

class TutorDetailScreen extends StatefulWidget {
  final Tutor tutor;

  const TutorDetailScreen({super.key, required this.tutor});

  @override
  State<TutorDetailScreen> createState() => _TutorDetailScreenState();
}

class _TutorDetailScreenState extends State<TutorDetailScreen> {
  Map<String, dynamic> _ratingStats = {'averageRating': 0.0, 'reviewCount': 0};

  @override
  void initState() {
    super.initState();
    _loadRatingStats();
  }

  Future<void> _loadRatingStats() async {
    final stats = await ReviewService.instance.getTutorRatingStats(
      widget.tutor.userId,
    );
    setState(() {
      _ratingStats = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tutor = widget.tutor;
    final rating = _ratingStats['averageRating'] > 0
        ? _ratingStats['averageRating']
        : 0.0;
    final reviewCount = _ratingStats['reviewCount'];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header con fondo azul marino
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 60),
              decoration: const BoxDecoration(
                color: AppTheme.darkNavy,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Column(
                children: [
                  // Back button y Favorite
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.arrow_back_ios,
                              color: AppTheme.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Back',
                              style: TextStyle(
                                color: AppTheme.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D3655),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.favorite_border,
                          color: AppTheme.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Avatar con rating
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppTheme.mediumGray.withValues(alpha: 77),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppTheme.yellow, width: 3),
                          image: tutor.avatarPath != null
                              ? DecorationImage(
                                  image: FileImage(File(tutor.avatarPath!)),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: tutor.avatarPath == null
                            ? Center(
                                child: Text(
                                  tutor.imagePlaceholder ?? "T",
                                  style: const TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkGray,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      if (rating > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.yellow,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 16,
                                color: AppTheme.darkNavy,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${rating.toStringAsFixed(1)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Nombre
                  Text(
                    tutor.fullName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Badge
                  Text(
                    '${tutor.degree} • ${tutor.hourlyRate.toStringAsFixed(0)}/hr',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.mediumGray,
                    ),
                  ),
                  if (reviewCount > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '$reviewCount reviews',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.mediumGray,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Contenido scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // About Me
                    _buildSection(
                      title: 'ABOUT ME',
                      child: Text(
                        tutor.bio ??
                            'Hi! I\'m ${tutor.fullName.split(' ').first}, a ${tutor.year.toLowerCase()} ${tutor.degree} tutor. I love helping students achieve their academic goals.',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppTheme.darkGray,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Major
                    _buildSection(
                      title: 'MAJOR',
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF2FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.school_outlined,
                              color: Color(0xFF4A90E2),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tutor.degree,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                Text(
                                  'Year: ${tutor.year}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.mediumGray,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Subjects
                    _buildSection(
                      title: 'SUBJECTS',
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: tutor.subjects.map((subject) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.lightGray),
                            ),
                            child: Text(
                              subject,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: _buildSection(
                            child: Column(
                              children: [
                                Text(
                                  reviewCount > 0
                                      ? reviewCount.toString()
                                      : '0',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'REVIEWS',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mediumGray,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSection(
                            child: Column(
                              children: [
                                Text(
                                  '\$${tutor.hourlyRate.toStringAsFixed(0)}/hr',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'RATE',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.mediumGray,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Book Session Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 10),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookSessionScreen(tutor: tutor),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_today, size: 20),
                    label: const Text(
                      'Book Session',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.yellow,
                      foregroundColor: AppTheme.darkNavy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({String? title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 5),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.mediumGray,
                  letterSpacing: 1,
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
