import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import 'chat_list_screen.dart';
import 'chat_screen.dart';

class TeacherSessionsScreen extends StatefulWidget {
  const TeacherSessionsScreen({super.key});

  @override
  State<TeacherSessionsScreen> createState() => _TeacherSessionsScreenState();
}

class _TeacherSessionsScreenState extends State<TeacherSessionsScreen> {
  List<Session> _upcomingSessions = [];
  List<Session> _historySessions = [];
  bool _isLoading = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final user = UserService.instance.currentUser;
    if (user != null) {
      final upcoming = await SessionService.instance.getUpcomingSessions(
        user.id!,
        false,
      );
      final history = await SessionService.instance.getSessionHistory(
        user.id!,
        false,
      );

      setState(() {
        _upcomingSessions = upcoming;
        _historySessions = history;
        _isLoading = false;
      });
    }
  }

  Future<User?> _getStudent(int studentId) async {
    return await UserService.instance.getUserById(studentId);
  }

  Future<void> _confirmSession(int sessionId) async {
    await SessionService.instance.confirmSession(sessionId);
    _loadSessions();
  }

  Future<void> _cancelSession(int sessionId) async {
    await SessionService.instance.cancelSession(sessionId);
    _loadSessions();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessionDate = DateTime(date.year, date.month, date.day);

    if (sessionDate == today) return 'Today';
    if (sessionDate == today.add(const Duration(days: 1))) return 'Tomorrow';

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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Color _getStatusColor(SessionStatus status) {
    switch (status) {
      case SessionStatus.confirmed:
        return Colors.green;
      case SessionStatus.pending:
        return AppTheme.yellow;
      case SessionStatus.completed:
        return const Color(0xFF4A90E2);
      case SessionStatus.cancelled:
        return Colors.red;
    }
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
              width: double.infinity,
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
                    children: [
                      const Expanded(
                        child: Text(
                          'My Sessions',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Manage your tutoring appointments',
                    style: TextStyle(fontSize: 14, color: AppTheme.mediumGray),
                  ),
                  const SizedBox(height: 24),
                  // Tab Selector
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
            // Sessions List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadSessions,
                      child: _selectedTab == 2
                          ? const ChatListScreen()
                          : _selectedTab == 0
                          ? _upcomingSessions.isEmpty
                                ? _buildEmptyState(
                                    'No upcoming sessions',
                                    'Your confirmed appointments will appear here',
                                  )
                                : ListView.builder(
                                    padding: const EdgeInsets.all(20),
                                    itemCount: _upcomingSessions.length,
                                    itemBuilder: (context, index) {
                                      return _buildSessionCard(
                                        _upcomingSessions[index],
                                      );
                                    },
                                  )
                          : _historySessions.isEmpty
                          ? _buildEmptyState(
                              'No history',
                              'Past sessions will appear here',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(20),
                              itemCount: _historySessions.length,
                              itemBuilder: (context, index) {
                                return _buildSessionCard(
                                  _historySessions[index],
                                );
                              },
                            ),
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

  Widget _buildSessionCard(Session session) {
    final isPending = session.status == SessionStatus.pending;
    final isConfirmed = session.status == SessionStatus.confirmed;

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
          // Student info row
          Row(
            children: [
              // Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppTheme.mediumGray.withValues(alpha: 77),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    session.subject.substring(0, 1),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGray,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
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
                              session.status,
                            ).withValues(alpha: 38),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            session.status.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _getStatusColor(session.status),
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
          const SizedBox(height: 16),
          // Date
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: AppTheme.mediumGray,
              ),
              const SizedBox(width: 10),
              Text(
                _formatDate(session.sessionDate),
                style: TextStyle(fontSize: 14, color: AppTheme.darkGray),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Time
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: AppTheme.mediumGray),
              const SizedBox(width: 10),
              Text(
                '${session.startTime} - ${session.endTime}',
                style: TextStyle(fontSize: 14, color: AppTheme.darkGray),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Location
          Row(
            children: [
              Icon(
                session.isVirtual
                    ? Icons.videocam_outlined
                    : Icons.location_on_outlined,
                size: 16,
                color: AppTheme.mediumGray,
              ),
              const SizedBox(width: 10),
              Text(
                session.location ??
                    (session.isVirtual ? 'Virtual' : 'In-Person'),
                style: TextStyle(fontSize: 14, color: AppTheme.darkGray),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Action buttons
          if (isPending) ...[
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => _confirmSession(session.id!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: AppTheme.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _cancelSession(session.id!),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text(
                      'Decline',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ] else if (isConfirmed) ...[
            Row(
              children: [
                Expanded(
                  flex: 3,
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
                    child: const Text(
                      'Start Session',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Chat Button
                FutureBuilder<User?>(
                  future: _getStudent(session.studentId),
                  builder: (context, snapshot) {
                    final student = snapshot.data;
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              session: session,
                              otherUserName: student?.fullName ?? 'Student',
                              otherUserAvatar: student?.avatarPath,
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
            ),
          ],
        ],
      ),
    );
  }
}
