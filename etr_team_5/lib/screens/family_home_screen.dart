
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../auth.dart';
import '../mock_data.dart';
import '../widgets.dart';
import 'edit_student_screen.dart';
import 'my_events_screen.dart';
import 'role_select_screen.dart';

class FamilyHomeScreen extends StatefulWidget {
  const FamilyHomeScreen({super.key});

  @override
  State<FamilyHomeScreen> createState() => _FamilyHomeScreenState();
}

class _FamilyHomeScreenState extends State<FamilyHomeScreen> {
  DateTime _selected = kToday;

  Future<void> _go(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );

    if (mounted) setState(() {});
  }

  Future<void> _addChild() async {
    final name = TextEditingController();
    final dob = TextEditingController();
    String? err;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Add another child'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: "Child's name",
                  errorText: err,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dob,
                decoration: const InputDecoration(
                  labelText: 'Date of birth (YYYY-MM-DD)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  setD(() => err = 'Enter a name');
                } else {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Add child'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || !mounted) return;
    if (!requireOnline(context)) return;

    auth.addChild(name.text, dob.text);

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = db.myChild;
    final kids = auth.children;

    final mine = db.events
        .where((e) => e.enrolled.contains(s.id))
        .toList();

    final dayEvents = mine
        .where((e) => DateUtils.isSameDay(e.date, _selected))
        .toList();

    final upcoming = mine
        .where((e) => !e.date.isBefore(kToday))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Dashboard'),
        actions: const [
          OnlineToggle(),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OfflineBanner(),

          // Personalized welcome card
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FAMILY PORTAL',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Hello, ${auth.current?.name ?? "there"}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  "Here's what's happening with ${s.name}.",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Colors.white,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        '$upcoming upcoming activities',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Child selector
          if (kids.length > 1) ...[
            const SectionTitle('Select child'),

            DropdownButtonFormField<String>(
              initialValue: s.id,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              items: [
                for (final c in kids)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(c.name),
                  ),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    auth.selectedChildId = v;
                    _selected = kToday;
                  });
                }
              },
            ),
          ],

          // Forms
          const SectionTitle('Registration status'),

          FormProgressBanner(student: s),

          // Calendar
          const SectionTitle('Activity calendar'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: CalendarDatePicker(
                initialDate: kToday,
                firstDate: DateTime(2026),
                lastDate: DateTime(2027, 12, 31),
                currentDate: kToday,
                onDateChanged: (d) {
                  setState(() => _selected = d);
                },
              ),
            ),
          ),

          // Selected date events
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SectionTitle(
                  'Schedule · ${fmtDate(_selected)}',
                ),
              ),
              if (dayEvents.isNotEmpty)
                Text(
                  '${dayEvents.length} events',
                  style: const TextStyle(
                    color: YouthTheme.indigo,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
            ],
          ),

          if (dayEvents.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.event_available,
                      size: 35,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No events on ${fmtDate(_selected)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Check another date to see upcoming activities.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          for (final e in dayEvents)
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${e.time}\n${e.location}',
                ),
                isThreeLine: true,
              ),
            ),

          // Quick actions
          const SectionTitle('Quick actions'),

          FilledButton.icon(
            icon: const Icon(Icons.event_available),
            label: const Text('Browse my events'),
            onPressed: () => _go(const MyEventsScreen()),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit student information'),
            onPressed: () => _go(const EditStudentScreen()),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add another child'),
            onPressed: _addChild,
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            icon: const Icon(Icons.message_outlined),
            label: const Text('Message staff'),
            onPressed: () async {
              await showMessageDialog(
                context,
                'Parent of ${s.name}',
              );

              if (mounted) setState(() {});
            },
          ),

          const SizedBox(height: 20),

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
