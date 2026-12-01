
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../widgets.dart';
import 'attendance_screen.dart';
import 'edit_event_screen.dart';
import 'role_select_screen.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  Future<void> _go(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final todays = db.events
        .where((e) => DateUtils.isSameDay(e.date, kToday))
        .toList();

    final ids = {for (final e in todays) ...e.enrolled};

    final alertKids = db.students
        .where((s) => ids.contains(s.id) && s.allergies.isNotEmpty)
        .toList();

    final checkedIn = db.students
        .where((s) => ids.contains(s.id) && s.present)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Staff Dashboard'),
        actions: const [OnlineToggle()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OfflineBanner(),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: YouthTheme.primaryGradient,
              borderRadius: BorderRadius.all(Radius.circular(21)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.waving_hand_rounded,
                      color: Color(0xFFFFD166),
                      size: 23,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'STAFF PORTAL',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ready for today?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Everything you need to manage your programs.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _StaffMetric(
                        value: '${ids.length}',
                        label: 'Students',
                        icon: Icons.people_alt_rounded,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _StaffMetric(
                        value: '$checkedIn',
                        label: 'Checked in',
                        icon: Icons.check_circle_rounded,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _StaffMetric(
                        value: '${alertKids.length}',
                        label: 'Alerts',
                        icon: Icons.warning_amber_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SectionTitle("Today's programs"),

          if (todays.isEmpty)
            const _EmptyStaffState(
              icon: Icons.event_busy,
              title: 'No programs today',
              subtitle: 'There are currently no scheduled activities.',
            ),

          for (final e in todays)
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _go(AttendanceScreen(event: e)),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      Container(
                        width: 53,
                        height: 53,
                        decoration: BoxDecoration(
                          gradient: YouthTheme.blueGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: YouthTheme.navy,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${e.time} · ${e.location}',
                              style: const TextStyle(
                                color: YouthTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${e.enrolled.length} enrolled students',
                              style: const TextStyle(
                                color: YouthTheme.blue,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: YouthTheme.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SectionTitle('Safety alerts'),

          if (alertKids.isEmpty)
            const _EmptyStaffState(
              icon: Icons.verified_user_rounded,
              title: 'All clear!',
              subtitle: 'No medical alerts for today\'s students.',
            ),

          for (final s in alertKids)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFFFD4D4)),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFDADA),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD94B4B),
                  ),
                ),
                title: Text(
                  s.name,
                  style: const TextStyle(
                    color: Color(0xFF9E3030),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  'Allergy: ${s.allergies.join(", ")}',
                  style: const TextStyle(
                    color: Color(0xFF9E3030),
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFFD94B4B),
                ),
                onTap: () {
                  showStudentDetails(
                    context,
                    s,
                    viewer: UserRole.staff,
                  );
                },
              ),
            ),

          const SectionTitle('Family messages'),

          if (db.messages.isEmpty)
            const _EmptyStaffState(
              icon: Icons.mark_email_read_outlined,
              title: 'No new messages',
              subtitle: 'Family messages will appear here.',
            ),

          for (final m in db.messages)
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAE7FF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.message_rounded,
                    color: YouthTheme.purple,
                  ),
                ),
                title: Text(
                  m.from,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(m.text),
              ),
            ),

          const SectionTitle('Quick actions'),

          OutlinedButton.icon(
            icon: const Icon(Icons.message_rounded),
            label: const Text('Message families'),
            onPressed: () async {
              await showMessageDialog(context, 'Staff');
              if (mounted) setState(() {});
            },
          ),

          const SizedBox(height: 10),

          FilledButton.icon(
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Create event'),
            onPressed: () => _go(const EditEventScreen()),
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            onPressed: () => signOut(context),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _StaffMetric extends StatelessWidget {
  const _StaffMetric({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 21),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStaffState extends StatelessWidget {
  const _EmptyStaffState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(
              icon,
              size: 34,
              color: YouthTheme.teal,
            ),
            const SizedBox(height: 9),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: YouthTheme.navy,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: YouthTheme.muted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
