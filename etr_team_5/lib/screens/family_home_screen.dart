import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../auth.dart';
import '../mock_data.dart';
import '../shell.dart';
import '../widgets.dart';
import 'edit_student_screen.dart';
import 'my_events_screen.dart';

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
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
          title: const Row(
            children: [
              IconTile(Icons.person_add_alt_1_rounded, color: YouthTheme.purple, size: 42),
              SizedBox(width: 12),
              Text('Add another child'),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: "Child's name",
                    prefixIcon: const Icon(Icons.face_rounded, size: 20),
                    errorText: err,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dob,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth (YYYY-MM-DD)',
                    prefixIcon: Icon(Icons.cake_rounded, size: 20),
                  ),
                ),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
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

  Widget _quickAction({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Panel(
      onTap: onTap,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconTile(icon, color: color, size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: YouthTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: YouthTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: YouthTheme.muted),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = db.myChild;
    final kids = auth.children;

    final mine = db.events.where((e) => e.enrolled.contains(s.id)).toList();

    final dayEvents =
        mine.where((e) => DateUtils.isSameDay(e.date, _selected)).toList();

    final upcomingList = mine.where((e) => !e.date.isBefore(kToday)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final upcoming = upcomingList.length;

    final total = s.forms.length;
    final done = total - s.missingForms.length;

    return AppShell(
      title: 'Family dashboard',
      subtitle: 'Welcome back, ${auth.current?.name ?? "there"}',
      current: NavKey.home,
      child: PageList(
        children: [
          const OfflineBanner(),
          HeroBanner(
            icon: Icons.family_restroom_rounded,
            eyebrow: 'Family portal',
            title: 'Hello, ${auth.current?.name ?? "there"}!',
            subtitle: "Here's what's happening with ${s.name}.",
            footer: Row(
              children: [
                Expanded(
                  child: HeroStat(
                    value: '$upcoming',
                    label: 'Upcoming activities',
                    icon: Icons.calendar_month_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: HeroStat(
                    value: '$done/$total',
                    label: 'Forms completed',
                    icon: Icons.assignment_turned_in_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: HeroStat(
                    value: upcomingList.isEmpty ? '-' : fmtDate(upcomingList.first.date),
                    label: 'Next activity',
                    icon: Icons.event_available_rounded,
                  ),
                ),
              ],
            ),
          ),

          // Child selector
          if (kids.length > 1) ...[
            const SectionTitle('Select child'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in kids)
                  ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: c.id == s.id
                          ? Colors.white.withValues(alpha: 0.25)
                          : YouthTheme.purple.withValues(alpha: 0.12),
                      child: Text(
                        c.name.isEmpty ? '?' : c.name[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: c.id == s.id ? Colors.white : YouthTheme.purple,
                        ),
                      ),
                    ),
                    label: Text(c.name),
                    selected: c.id == s.id,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: c.id == s.id ? Colors.white : YouthTheme.navy,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    onSelected: (_) {
                      setState(() {
                        auth.selectedChildId = c.id;
                        _selected = kToday;
                      });
                    },
                  ),
              ],
            ),
          ],

          const SectionTitle('Registration status'),
          FormProgressBanner(student: s),

          const SectionTitle('Activity calendar'),
          TwoCol(
            leftFlex: 5,
            rightFlex: 4,
            left: Panel(
              padding: const EdgeInsets.all(10),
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
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Schedule · ${fmtDate(_selected)}',
                          style: const TextStyle(
                            color: YouthTheme.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (dayEvents.isNotEmpty)
                        Pill(
                          '${dayEvents.length} event${dayEvents.length == 1 ? "" : "s"}',
                          color: YouthTheme.purple,
                        ),
                    ],
                  ),
                ),
                if (dayEvents.isEmpty)
                  EmptyState(
                    icon: Icons.event_available_rounded,
                    color: YouthTheme.blue,
                    title: 'No events on ${fmtDate(_selected)}',
                    subtitle: 'Pick another date to see upcoming activities.',
                  ),
                for (final e in dayEvents)
                  Panel(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        DateBadge(e.date, color: YouthTheme.purple),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.name,
                                style: const TextStyle(
                                  color: YouthTheme.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded,
                                      size: 15, color: YouthTheme.blue),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      e.time,
                                      style: const TextStyle(
                                        color: YouthTheme.muted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.location_on_rounded,
                                      size: 15, color: YouthTheme.blue),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      e.location,
                                      style: const TextStyle(
                                        color: YouthTheme.muted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SectionTitle('Quick actions'),
          CardGrid(
            minWidth: 320,
            children: [
              _quickAction(
                icon: Icons.event_available_rounded,
                color: YouthTheme.purple,
                title: 'Browse activities',
                subtitle: 'Register or withdraw',
                onTap: () => _go(const MyEventsScreen()),
              ),
              _quickAction(
                icon: Icons.edit_rounded,
                color: YouthTheme.teal,
                title: 'Edit student info',
                subtitle: 'Allergies, contacts, forms',
                onTap: () => _go(const EditStudentScreen()),
              ),
              _quickAction(
                icon: Icons.person_add_alt_1_rounded,
                color: YouthTheme.blue,
                title: 'Add another child',
                subtitle: 'Create a new profile',
                onTap: _addChild,
              ),
              _quickAction(
                icon: Icons.send_rounded,
                color: YouthTheme.orange,
                title: 'Message staff',
                subtitle: 'Ask a question',
                onTap: () async {
                  await showMessageDialog(context, 'Parent of ${s.name}');
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}