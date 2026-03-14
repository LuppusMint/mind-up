import 'package:flutter/material.dart';
import '../models/availability_model.dart';
import '../services/availability_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';

class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  int _selectedDayIndex = 0;
  bool _isLoading = true;
  Map<int, List<Availability>> _availabilityByDay = {};

  final List<String> _dayNames = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];
  final List<String> _fullDayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    final user = UserService.instance.currentUser;
    if (user != null) {
      final availability = await AvailabilityService.instance
          .getAvailabilityByDays(user.id!);
      setState(() {
        _availabilityByDay = availability;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleAvailability(int availabilityId, bool isActive) async {
    await AvailabilityService.instance.updateAvailabilityStatus(
      availabilityId,
      !isActive,
    );
    _loadAvailability();
  }

  Future<void> _addTimeSlot(String timeSlot) async {
    final user = UserService.instance.currentUser;
    if (user != null) {
      await AvailabilityService.instance.addCustomTimeSlot(
        user.id!,
        _selectedDayIndex + 1,
        timeSlot,
      );
      _loadAvailability();
    }
  }

  Future<void> _deleteTimeSlot(int availabilityId) async {
    await AvailabilityService.instance.deleteAvailability(availabilityId);
    _loadAvailability();
  }

  void _showAddTimeSlotDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Time Slot'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g., 10:00 AM - 11:00 AM',
            labelText: 'Time Range',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _addTimeSlot(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  List<Availability> _getCurrentDayAvailability() {
    return _availabilityByDay[_selectedDayIndex + 1] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadAvailability,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      // Header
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2D3655),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.calendar_today,
                                        color: AppTheme.yellow,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Availability',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2D3655),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.settings,
                                    color: AppTheme.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Manage your weekly schedule',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.mediumGray,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Weekly Schedule
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          'Weekly Schedule',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Day Selector
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (index) {
                            final isSelected = index == _selectedDayIndex;
                            final dayAvailability =
                                _availabilityByDay[index + 1] ?? [];
                            final hasActiveSlots = dayAvailability.any(
                              (a) => a.isActive,
                            );

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedDayIndex = index;
                                });
                              },
                              child: Container(
                                width: 46,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.darkNavy
                                      : AppTheme.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: hasActiveSlots && !isSelected
                                      ? Border.all(
                                          color: AppTheme.yellow,
                                          width: 2,
                                        )
                                      : null,
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: AppTheme.darkNavy.withValues(
                                              alpha: 30,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _dayNames[index],
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? AppTheme.yellow
                                            : AppTheme.mediumGray,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (hasActiveSlots)
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppTheme.yellow
                                              : Colors.green,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Slots Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_fullDayNames[_selectedDayIndex].toUpperCase()} SLOTS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.mediumGray,
                                letterSpacing: 1,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                final user = UserService.instance.currentUser;
                                if (user != null) {
                                  // Toggle all slots for this day
                                  final daySlots =
                                      _availabilityByDay[_selectedDayIndex +
                                          1] ??
                                      [];
                                  final allActive = daySlots.every(
                                    (s) => s.isActive,
                                  );
                                  for (var slot in daySlots) {
                                    await AvailabilityService.instance
                                        .updateAvailabilityStatus(
                                          slot.id!,
                                          !allActive,
                                        );
                                  }
                                  _loadAvailability();
                                }
                              },
                              child: Text(
                                'Toggle All',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.darkNavy,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Time Slots
                      ..._getCurrentDayAvailability().map(
                        (slot) => _buildTimeSlot(slot),
                      ),
                      if (_getCurrentDayAvailability().isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.schedule_outlined,
                                  size: 64,
                                  color: AppTheme.mediumGray,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No time slots',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Add your availability for this day',
                                  style: TextStyle(
                                    color: AppTheme.mediumGray,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Add Custom Time Slot
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: GestureDetector(
                          onTap: _showAddTimeSlotDialog,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppTheme.mediumGray.withValues(
                                  alpha: 50,
                                ),
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, color: AppTheme.mediumGray),
                                const SizedBox(width: 8),
                                Text(
                                  'Add custom time slot',
                                  style: TextStyle(
                                    color: AppTheme.mediumGray,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Stats
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(16),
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
                              const Text(
                                'Availability Summary',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildStatItem(
                                      'Active Slots',
                                      _availabilityByDay.values
                                          .expand((list) => list)
                                          .where((a) => a.isActive)
                                          .length
                                          .toString(),
                                      Icons.check_circle,
                                      Colors.green,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildStatItem(
                                      'Total Slots',
                                      _availabilityByDay.values
                                          .expand((list) => list)
                                          .length
                                          .toString(),
                                      Icons.schedule,
                                      AppTheme.yellow,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildTimeSlot(Availability slot) {
    return Dismissible(
      key: Key(slot.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteTimeSlot(slot.id!),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: slot.isActive ? AppTheme.white : AppTheme.lightGray,
          borderRadius: BorderRadius.circular(16),
          boxShadow: slot.isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 5),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: slot.isActive
                    ? const Color(0xFFF5F5F5)
                    : AppTheme.mediumGray.withValues(alpha: 26),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.access_time,
                color: slot.isActive ? AppTheme.darkNavy : AppTheme.mediumGray,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.timeSlot,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: slot.isActive
                          ? AppTheme.darkNavy
                          : AppTheme.mediumGray,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    slot.isActive ? 'Available for booking' : 'Unavailable',
                    style: TextStyle(
                      fontSize: 13,
                      color: slot.isActive ? Colors.green : AppTheme.mediumGray,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: slot.isActive,
              onChanged: (value) =>
                  _toggleAvailability(slot.id!, slot.isActive),
              activeThumbColor: AppTheme.white,
              activeTrackColor: AppTheme.yellow,
              inactiveThumbColor: AppTheme.white,
              inactiveTrackColor: AppTheme.lightGray,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 26),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppTheme.mediumGray),
            ),
          ],
        ),
      ],
    );
  }
}
