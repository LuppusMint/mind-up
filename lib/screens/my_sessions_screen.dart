import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';
import '../services/review_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';
import 'rate_tutor_screen.dart';

class MySessionsScreen extends StatefulWidget {
  const MySessionsScreen({super.key});

  @override
  State<MySessionsScreen> createState() => _MySessionsScreenState();
}

class _MySessionsScreenState extends State<MySessionsScreen> {
  int _selectedTab = 0;
  List<Session> _upcomingSessions = [];
  List<Session> _historySessions = [];
  bool _isLoading = true;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = UserService.instance.currentUser;
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final user = UserService.instance.currentUser;
    if (user != null) {
      final upcoming = await SessionService.instance.getUpcomingSessions(
        user.id!,
        true,
      );
      final history = await SessionService.instance.getSessionHistory(
        user.id!,
        true,
      );

      setState(() {
        _upcomingSessions = upcoming;
        _historySessions = history;
        _isLoading = false;
      });
    }
  }

  Future<User?> _getTutor(int tutorId) async {
    return await UserService.instance.getUserById(tutorId);
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'completed':
        return const Color(0xFF4A90E2);
      case 'in-person':
        return const Color(0xFF4A90E2);
      case 'pending':
        return AppTheme.yellow;
      case 'cancelled':
        return Colors.red;
      default:
        return AppTheme.mediumGray;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'confirmed':
        return 'CONFIRMED';
      case 'completed':
        return 'COMPLETED';
      case 'in-person':
        return 'IN-PERSON';
      case 'pending':
        return 'PENDING';
      case 'cancelled':
        return 'CANCELLED';
      default:
        return status.toUpperCase();
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessionDate = DateTime(date.year, date.month, date.day);

    if (sessionDate == today) return 'Today';
    if (sessionDate == today.add(const Duration(days: 1))) return 'Tomorrow';

    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              decoration: const BoxDecoration(
                color: AppTheme.darkNavy,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Sessions',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D3655),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: AppTheme.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3655),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _selectedTab == 0
                                    ? AppTheme.yellow
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                'Upcoming',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedTab == 0
                                      ? AppTheme.darkNavy
                                      : AppTheme.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _selectedTab == 1
                                    ? AppTheme.yellow
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Text(
                                'History',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _selectedTab == 1
                                      ? AppTheme.darkNavy
                                      : AppTheme.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedTab = 2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: _selectedTab == 2
                                    ? AppTheme.yellow
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Messages',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _selectedTab == 2
                                          ? AppTheme.darkNavy
                                          : AppTheme.white,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chat_bubble,
                                    size: 16,
                                    color: _selectedTab == 2
                                        ? AppTheme.darkNavy
                                        : AppTheme.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _selectedTab == 2
                  ? const ChatListScreen()
                  : _selectedTab == 0
                  ? _upcomingSessions.isEmpty
                        ? _buildEmptyState(
                            'No upcoming sessions',
                            'Book a tutor to get started!',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: _upcomingSessions.length,
                            itemBuilder: (context, index) =>
                                _buildSessionCard(_upcomingSessions[index]),
                          )
                  : _historySessions.isEmpty
                  ? _buildEmptyState(
                      'No past sessions',
                      'Your completed sessions will appear here',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _historySessions.length,
                      itemBuilder: (context, index) =>
                          _buildSessionCard(_historySessions[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 80,
            color: AppTheme.mediumGray,
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkNavy,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            style: TextStyle(fontSize: 16, color: AppTheme.mediumGray),
          ),
        ],
      ),
    );
  }

  Future<bool> _hasReview(int sessionId) async {
    final review = await ReviewService.instance.getReviewBySession(sessionId);
    return review != null;
  }

  Widget _buildSessionCard(Session session) {
    final bool isCompleted = session.status == SessionStatus.completed;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 5),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.mediumGray.withValues(alpha: 77),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    session.subject.substring(0, 1),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGray,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          session.subject,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              session.status.name,
                            ).withValues(alpha: 38),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _getStatusText(session.status.name),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(session.status.name),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.topic ?? 'Tutoring Session',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.mediumGray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: AppTheme.mediumGray),
              const SizedBox(width: 6),
              Text(
                '${_formatDate(session.sessionDate)} • ${session.startTime}',
                style: TextStyle(fontSize: 13, color: AppTheme.mediumGray),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                session.isVirtual
                    ? Icons.videocam_outlined
                    : Icons.location_on_outlined,
                size: 14,
                color: session.isVirtual
                    ? const Color(0xFF4A90E2)
                    : AppTheme.mediumGray,
              ),
              const SizedBox(width: 6),
              Text(
                session.location ??
                    (session.isVirtual ? 'Virtual' : 'In-Person'),
                style: TextStyle(
                  fontSize: 13,
                  color: session.isVirtual
                      ? const Color(0xFF4A90E2)
                      : AppTheme.mediumGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isCompleted)
            FutureBuilder<bool>(
              future: _hasReview(session.id!),
              builder: (context, snapshot) {
                final hasReview = snapshot.data ?? false;
                return Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: hasReview
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RateTutorScreen(session: session),
                                ),
                              ).then((_) => _loadSessions()),
                        icon: Icon(
                          hasReview ? Icons.check : Icons.star,
                          size: 18,
                        ),
                        label: Text(hasReview ? 'Already Rated' : 'Rate Tutor'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hasReview
                              ? Colors.green
                              : AppTheme.yellow,
                          foregroundColor: AppTheme.darkNavy,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          else
            Row(
              children: [
                Expanded(
                  flex: session.status == SessionStatus.confirmed ? 3 : 2,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.yellow,
                      foregroundColor: AppTheme.darkNavy,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          session.status == SessionStatus.confirmed
                              ? 'Join Meeting'
                              : 'View Details',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (session.status == SessionStatus.confirmed) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_forward, size: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                if (session.status == SessionStatus.confirmed) ...[
                  const SizedBox(width: 12),
                  // Chat Button
                  FutureBuilder<User?>(
                    future: _getTutor(session.tutorId),
                    builder: (context, snapshot) {
                      final tutor = snapshot.data;
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                session: session,
                                otherUserName: tutor?.fullName ?? 'Tutor',
                                otherUserAvatar: tutor?.avatarPath,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D3655),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.chat_bubble,
                            color: AppTheme.yellow,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                if (session.status == SessionStatus.pending) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        await SessionService.instance.cancelSession(
                          session.id!,
                        );
                        _loadSessions();
                      },
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
