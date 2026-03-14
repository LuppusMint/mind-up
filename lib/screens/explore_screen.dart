import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.darkNavy,
        title: const Text('Explore', style: TextStyle(color: AppTheme.white)),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 80, color: AppTheme.mediumGray),
            const SizedBox(height: 24),
            Text(
              'Explore Tutors',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Coming Soon...',
              style: TextStyle(fontSize: 16, color: AppTheme.mediumGray),
            ),
          ],
        ),
      ),
    );
  }
}
