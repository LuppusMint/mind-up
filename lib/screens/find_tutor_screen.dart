import 'package:flutter/material.dart';
import '../models/tutor_model.dart';
import '../services/review_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import '../widgets/featured_tutor_card.dart';
import '../widgets/subject_chip.dart';
import '../widgets/tutor_list_item.dart';

class FindTutorScreen extends StatefulWidget {
  const FindTutorScreen({super.key});

  @override
  State<FindTutorScreen> createState() => _FindTutorScreenState();
}

class _FindTutorScreenState extends State<FindTutorScreen> {
  List<Tutor> _tutors = [];
  List<Tutor> _filteredTutors = [];
  List<Tutor> _recommendedTutors = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedSubject = 'All';
  bool _isSearching = false;

  final List<String> _subjects = [
    'All',
    'Computer Science',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'Engineering',
  ];

  @override
  void initState() {
    super.initState();
    _loadTutors();
  }

  Future<void> _loadTutors() async {
    final users = await UserService.instance.getAllTutors();

    final List<Tutor> tutors = [];
    for (final user in users) {
      final ratingStats = await ReviewService.instance.getTutorRatingStats(
        user.id!,
      );

      tutors.add(
        Tutor(
          userId: user.id!,
          fullName: user.fullName,
          email: user.email,
          degree: user.major ?? 'General Tutoring',
          year: user.year ?? 'Senior',
          subjects: ['Mathematics', 'Computer Science'],
          bio: user.bio,
          hourlyRate: user.hourlyRate,
          imagePlaceholder: user.fullName.substring(0, 1).toUpperCase(),
          avatarPath: user.avatarPath,
          rating: ratingStats['averageRating'] > 0
              ? ratingStats['averageRating']
              : 0.0,
          reviewCount: ratingStats['reviewCount'],
        ),
      );
    }

    // Recomendaciones: tutores con mejor rating (limitado a 3)
    final sortedByRating = List<Tutor>.from(tutors)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    final recommended = sortedByRating
        .where((t) => t.rating > 0)
        .take(3)
        .toList();

    setState(() {
      _tutors = tutors;
      _filteredTutors = tutors;
      _recommendedTutors = recommended;
      _isLoading = false;
    });
  }

  void _filterTutors() {
    setState(() {
      _filteredTutors = _tutors.where((tutor) {
        final searchLower = _searchQuery.toLowerCase();
        final matchesSearch =
            _searchQuery.isEmpty ||
            tutor.fullName.toLowerCase().contains(searchLower) ||
            tutor.degree.toLowerCase().contains(searchLower) ||
            (tutor.bio != null &&
                tutor.bio!.toLowerCase().contains(searchLower)) ||
            tutor.subjects.any((s) => s.toLowerCase().contains(searchLower));

        final matchesSubject =
            _selectedSubject == 'All' ||
            tutor.subjects.any(
              (s) => s.toLowerCase().contains(_selectedSubject.toLowerCase()),
            );

        return matchesSearch && matchesSubject;
      }).toList();
      _isSearching = _searchQuery.isNotEmpty || _selectedSubject != 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              decoration: const BoxDecoration(
                color: AppTheme.darkNavy,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Find Tutors',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Search for the perfect tutor for you',
                    style: TextStyle(fontSize: 14, color: AppTheme.mediumGray),
                  ),
                  const SizedBox(height: 20),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 10),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      style: const TextStyle(color: AppTheme.darkNavy),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                          _filterTutors();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by name, subject, or major...',
                        hintStyle: TextStyle(color: AppTheme.mediumGray),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppTheme.darkNavy,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: AppTheme.mediumGray,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _filterTutors();
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Subject Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _subjects.map((subject) {
                        final isSelected = _selectedSubject == subject;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: SubjectChip(
                            label: subject,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                _selectedSubject = subject;
                                _filterTutors();
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadTutors,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            // Results Header
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _isSearching
                                        ? 'Search Results (${_filteredTutors.length})'
                                        : 'All Tutors (${_tutors.length})',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkNavy,
                                    ),
                                  ),
                                  if (_isSearching)
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _searchQuery = '';
                                          _selectedSubject = 'All';
                                          _filterTutors();
                                        });
                                      },
                                      child: const Text('Clear Filters'),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Tutors List
                            if (_filteredTutors.isEmpty)
                              Center(
                                child: Column(
                                  children: [
                                    const SizedBox(height: 60),
                                    Icon(
                                      Icons.search_off,
                                      size: 80,
                                      color: AppTheme.mediumGray,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No tutors found',
                                      style: TextStyle(
                                        color: AppTheme.darkNavy,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Try adjusting your search criteria',
                                      style: TextStyle(
                                        color: AppTheme.mediumGray,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ..._filteredTutors.map(
                                (tutor) => TutorListItem(tutor: tutor),
                              ),
                            const SizedBox(height: 24),
                            // Recommendations Section (only show when not searching)
                            if (!_isSearching &&
                                _recommendedTutors.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  children: [
                                    Text(
                                      'Recommended',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.darkNavy,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.verified,
                                      color: AppTheme.yellow,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'Top rated tutors based on student reviews',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.mediumGray,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Horizontal scroll for recommendations
                              SizedBox(
                                height: 220,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemCount: _recommendedTutors.length,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      width: 280,
                                      margin: const EdgeInsets.only(right: 16),
                                      child: FeaturedTutorCard(
                                        tutor: _recommendedTutors[index],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
