import 'dart:io';
import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';
import '../services/review_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  User? _user;
  List<Session> _todaySessions = [];
  List<Session> _upcomingSessions = [];
  Map<String, dynamic> _stats = {
    'totalSessions': 0,
    'totalEarnings': 0.0,
    'weeklyHours': 0.0,
    'uniqueStudents': 0,
    'pendingSessions': 0,
    'confirmedSessions': 0,
  };
  Map<String, dynamic> _ratingStats = {'averageRating': 0.0, 'reviewCount': 0};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = UserService.instance.currentUser;
    if (user != null) {
      final sessions = await SessionService.instance.getUpcomingSessions(
        user.id!,
        false,
      );
      final stats = await SessionService.instance.getSessionStats(
        user.id!,
        false,
      );
      final ratingStats = await ReviewService.instance.getTutorRatingStats(
        user.id!,
      );

      // Filtrar sesiones de hoy
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final todaySessions = sessions.where((s) {
        final sessionDate = DateTime(
          s.sessionDate.year,
          s.sessionDate.month,
          s.sessionDate.day,
        );
        return sessionDate == today;
      }).toList();

      // Próximas sesiones (no de hoy)
      final upcomingSessions = sessions
          .where((s) {
            final sessionDate = DateTime(
              s.sessionDate.year,
              s.sessionDate.month,
              s.sessionDate.day,
            );
            return sessionDate != today;
          })
          .take(3)
          .toList();

      setState(() {
        _user = user;
        _todaySessions = todaySessions;
        _upcomingSessions = upcomingSessions;
        _stats = stats;
        _ratingStats = ratingStats;
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmSession(int sessionId) async {
    await SessionService.instance.confirmSession(sessionId);
    _loadData(); // Recargar datos
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = _user;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Error loading dashboard')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Header con información del profesor
                Container(
                  padding: const EdgeInsets.all(20),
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
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppTheme.yellow,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.white,
                                width: 2,
                              ),
                              image: user.avatarPath != null
                                  ? DecorationImage(
                                      image: FileImage(File(user.avatarPath!)),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: user.avatarPath == null
                                ? Center(
                                    child: Text(
                                      user.fullName
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.darkNavy,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Welcome back,',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.mediumGray,
                                  ),
                                ),
                                Text(
                                  user.fullName,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      user.major ?? 'Tutor',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.yellow,
                                      ),
                                    ),
                                    if (_ratingStats['reviewCount'] > 0) ...[
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.star,
                                        size: 14,
                                        color: AppTheme.yellow,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${_ratingStats['averageRating'].toStringAsFixed(1)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.yellow,
                                        ),
                                      ),
                                      Text(
                                        ' (${_ratingStats['reviewCount']})',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.mediumGray,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Stats Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              '${_stats['uniqueStudents']}',
                              'Students',
                              Icons.people_outline,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              '${_stats['totalSessions']}',
                              'Sessions',
                              Icons.check_circle_outline,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              '\$${_stats['totalEarnings'].toStringAsFixed(0)}',
                              'Earned',
                              Icons.attach_money,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Weekly Hours Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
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
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.yellow.withValues(alpha: 30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.access_time,
                            color: AppTheme.yellow,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Hours',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.mediumGray,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_stats['weeklyHours'].toStringAsFixed(1)} hrs',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Last 7 days',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mediumGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Pending Sessions Alert
                if (_stats['pendingSessions'] > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.yellow.withValues(alpha: 50),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.yellow,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${_stats['pendingSessions']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Pending Requests',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                Text(
                                  'You have ${_stats['pendingSessions']} session(s) waiting for confirmation',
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
                  ),
                if (_stats['pendingSessions'] > 0) const SizedBox(height: 24),
                // Today's Sessions
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Sessions",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      if (_todaySessions.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.yellow.withValues(alpha: 30),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_todaySessions.length} scheduled',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.darkNavy,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_todaySessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 64,
                            color: AppTheme.mediumGray,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No sessions today',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.darkNavy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Check your availability to accept new bookings',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.mediumGray,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._todaySessions.map(
                    (session) => _buildSessionCard(session),
                  ),
                const SizedBox(height: 24),
                // Upcoming Sessions
                if (_upcomingSessions.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Upcoming Sessions",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._upcomingSessions.map(
                    (session) => _buildSessionCard(session),
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.white.withValues(alpha: 150), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.white,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.mediumGray)),
      ],
    );
  }

  Widget _buildSessionCard(Session session) {
    final isPending = session.status == SessionStatus.pending;
    final isConfirmed = session.status == SessionStatus.confirmed;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isPending
                                ? AppTheme.yellow.withValues(alpha: 30)
                                : isConfirmed
                                ? Colors.green.withValues(alpha: 30)
                                : AppTheme.lightGray,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            session.status.name.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isPending
                                  ? AppTheme.darkNavy
                                  : isConfirmed
                                  ? Colors.green
                                  : AppTheme.mediumGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.topic ?? 'Tutoring Session',
                      style: TextStyle(
                        fontSize: 13,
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
              Icon(Icons.access_time, size: 16, color: AppTheme.mediumGray),
              const SizedBox(width: 6),
              Text(
                '${session.startTime} - ${session.endTime}',
                style: TextStyle(fontSize: 13, color: AppTheme.darkGray),
              ),
              const SizedBox(width: 16),
              Icon(
                session.isVirtual
                    ? Icons.videocam_outlined
                    : Icons.location_on_outlined,
                size: 16,
                color: session.isVirtual
                    ? const Color(0xFF4A90E2)
                    : AppTheme.mediumGray,
              ),
              const SizedBox(width: 6),
              Text(
                session.isVirtual ? 'Virtual' : 'In-Person',
                style: TextStyle(
                  fontSize: 13,
                  color: session.isVirtual
                      ? const Color(0xFF4A90E2)
                      : AppTheme.darkGray,
                ),
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _confirmSession(session.id!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: AppTheme.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text(
                      'Decline',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (isConfirmed) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Session'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.yellow,
                  foregroundColor: AppTheme.darkNavy,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
