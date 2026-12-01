
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../widgets.dart';
import 'edit_event_screen.dart';
import 'role_select_screen.dart';

class DirectorHomeScreen extends StatefulWidget {
  const DirectorHomeScreen({super.key});

  @override
  State<DirectorHomeScreen> createState() => _DirectorHomeScreenState();
}

class _DirectorHomeScreenState extends State<DirectorHomeScreen> {
  Future<void> _go(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = db.students.length;
    final present = db.students.where((s) => s.present).length;
    final missing = db.students.where((s) => s.missingForms.isNotEmpty).toList();

    final formsDone = db.students.fold<int>(
      0,
      (a, s) => a + s.forms.values.where((v) => v).length,
    );

    final formsAll = db.students.fold<int>(
      0,
      (a, s) => a + s.forms.length,
    );

    final pct = formsAll == 0 ? 0 : (100 * formsDone / formsAll).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Director Dashboard'),
        actions: const [OnlineToggle()],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OfflineBanner(),

          // Welcome header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  YouthTheme.navy,
                  YouthTheme.indigo,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ADMINISTRATION',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Program overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Manage enrollment, programs, and student information.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SectionTitle('Enrollment overview'),

          // Dashboard metrics
          Row(
            children: [
              Expanded(
                child: _DirectorMetric(
                  title: 'Students',
                  value: '$total',
                  icon: Icons.people_alt_outlined,
                  color: const Color(0xFFE9EDFF),
                  iconColor: YouthTheme.indigo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DirectorMetric(
                  title: 'Programs',
                  value: '${db.events.length}',
                  icon: Icons.event_note,
                  color: const Color(0xFFE5F5ED),
                  iconColor: YouthTheme.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DirectorMetric(
                  title: 'Present',
                  value: '$present',
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFFFFF3E0),
                  iconColor: YouthTheme.warning,
                ),
              ),
            ],
          ),

          const SectionTitle('Alerts requiring action'),

          if (missing.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(
                  Icons.check_circle,
                  color: YouthTheme.success,
                ),
                title: Text('Everything is up to date!'),
                subtitle: Text('No missing forms to review.'),
              ),
            ),

          for (final s in missing)
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF0E0),
                  child: Icon(
                    Icons.description_outlined,
                    color: YouthTheme.warning,
                  ),
                ),
                title: Text(
                  s.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Missing: ${s.missingForms.join(", ")}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showStudentDetails(
                    context,
                    s,
                    viewer: UserRole.director,
                  );
                },
              ),
            ),

          const SectionTitle('Programs & events'),

          for (final e in db.events)
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE9EDFF),
                  child: Icon(
                    Icons.event,
                    color: YouthTheme.indigo,
                  ),
                ),
                title: Text(
                  e.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${fmtDate(e.date)} · ${e.enrolled.length}/${e.capacity} enrolled',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _go(EditEventScreen(event: e)),
              ),
            ),

          const SizedBox(height: 8),

          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Create new event'),
            onPressed: () => _go(const EditEventScreen()),
          ),

          const SectionTitle('Data reports'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Student attendance',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$present / $total',
                        style: const TextStyle(
                          color: YouthTheme.indigo,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : present / total,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Form completion',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$pct%',
                        style: const TextStyle(
                          color: YouthTheme.indigo,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: pct / 100,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$formsDone of $formsAll forms completed',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SectionTitle('Student profiles'),

          for (final s in db.students)
            StudentCard(
              student: s,
              subtitle: s.directorNote.isEmpty
                  ? null
                  : 'Note: ${s.directorNote}',
              onTap: () {
                showStudentDetails(
                  context,
                  s,
                  viewer: UserRole.director,
                );
              },
            ),

          const SectionTitle('Messages'),

          if (db.messages.isEmpty)
            const Text('No messages yet.'),

          for (final m in db.messages)
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE9EDFF),
                  child: Icon(
                    Icons.message_outlined,
                    color: YouthTheme.indigo,
                  ),
                ),
                title: Text(m.from),
                subtitle: Text(m.text),
              ),
            ),

          OutlinedButton.icon(
            icon: const Icon(Icons.send_outlined),
            label: const Text('Send message'),
            onPressed: () async {
              await showMessageDialog(context, 'Director');
              if (mounted) setState(() {});
            },
          ),

          const SectionTitle('Recent activity'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (db.auditLog.isEmpty)
                    const Text('No activity recorded yet.'),

                  for (final line in db.auditLog.take(10))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 7,
                            color: YouthTheme.indigo,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              line,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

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

// Dashboard metric card
class _DirectorMetric extends StatelessWidget {
  const _DirectorMetric({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconColor,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(
                icon,
                color: iconColor,
                size: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: YouthTheme.navy,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
