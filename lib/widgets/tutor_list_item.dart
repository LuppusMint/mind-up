import 'dart:io';
import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import '../screens/tutor_detail_screen.dart';
import '../themes/app_theme.dart';

class TutorListItem extends StatelessWidget {
  final Tutor tutor;

  const TutorListItem({super.key, required this.tutor});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TutorDetailScreen(tutor: tutor),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 13),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.mediumGray.withValues(alpha: 77),
                borderRadius: BorderRadius.circular(10),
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGray,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tutor.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tutor.degree,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.mediumGray,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tutor.subjects.join(' • '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.darkGray,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Icon(Icons.star, color: AppTheme.yellow, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${tutor.rating}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
