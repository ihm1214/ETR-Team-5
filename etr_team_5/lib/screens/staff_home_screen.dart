import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';
import 'attendance_screen.dart';
import 'edit_event_screen.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key, this.section = StaffSection.dashboard});

  final StaffSection section;

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  @override
  void initState() {
    super.initState();
    dataTick.addListener(_refresh);
  }

  @override
  void dispose() {
    dataTick.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _go(Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  Future<void> _message() async {
    await showMessageDialog(context, 'Staff');
    if (mounted) setState(() {});
  }

  Widget _viewAll(StaffSection section) => TextButton(
        onPressed: () => goTo(context, StaffHomeScreen(section: section)),
        child: const Text('View all'),
      );

  Widget _programTile(ProgramEvent e) {
    final isToday = DateUtils.isSameDay(e.date, kToday);
    final progress = e.capacity <= 0
        ? 0.0
        : (e.enrolled.length / e.capacity).clamp(0.0, 1.0).toDouble();
    final color = isToday ? YouthTheme.blue : YouthTheme.purple;

    return Panel(
      onTap: () => _go(AttendanceScreen(event: e)),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          DateBadge(e.date, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        e.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          color: YouthTheme.navy,
                        ),
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Pill('TODAY', color: color),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${e.time} · ${e.location}',
                  style: const TextStyle(color: YouthTheme.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: color.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${e.enrolled.length} of ${e.capacity} enrolled',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, color: YouthTheme.muted),
        ],
      ),
    );
  }

  List<Widget> _dashboard() {
    final todays = db.events
        .where((e) => DateUtils.isSameDay(e.date, kToday))
        .toList();
    final ids = {for (final e in todays) ...e.enrolled};
    final alertKids = todaysAlertKids();
    final checkedIn =
        db.students.where((s) => ids.contains(s.id) && s.present).length;

    return [
      const OfflineBanner(),
      HeroBanner(
        icon: Icons.badge_rounded,
        eyebrow: 'Staff portal',
        title: 'Ready for today?',
        subtitle: 'Everything you need to manage your programs.',
        gradient: YouthTheme.primaryGradient,
        footer: Row(
          children: [
            Expanded(
              child: HeroStat(
                value: '${ids.length}',
                label: 'Students',
                icon: Icons.people_alt_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HeroStat(
                value: '$checkedIn',
                label: 'Checked in',
                icon: Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HeroStat(
                value: '${alertKids.length}',
                label: 'Alerts',
                icon: Icons.warning_amber_rounded,
              ),
            ),
          ],
        ),
      ),
      TwoCol(
        left: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle("Today's programs", trailing: _viewAll(StaffSection.programs)),
            if (todays.isEmpty)
              const EmptyState(
                icon: Icons.event_busy_rounded,
                color: YouthTheme.blue,
                title: 'No programs today',
                subtitle: 'There are currently no scheduled activities.',
              ),
            for (final e in todays) _programTile(e),
          ],
        ),
        right: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle('Safety alerts', trailing: _viewAll(StaffSection.alerts)),
            if (alertKids.isEmpty)
              const EmptyState(
                icon: Icons.verified_user_rounded,
                title: 'All clear!',
                subtitle: "No medical alerts for today's students.",
              ),
            for (final s in alertKids)
              AlertStudentTile(
                student: s,
                onTap: () => showStudentDetails(context, s, viewer: UserRole.staff),
              ),
          ],
        ),
      ),
      SectionTitle('Family messages', trailing: _viewAll(StaffSection.messages)),
      if (db.messages.isEmpty)
        const EmptyState(
          icon: Icons.mark_email_read_rounded,
          title: 'No new messages',
          subtitle: 'Family messages will appear here.',
        ),
      for (final m in db.messages.take(3)) MessageTile(m),
    ];
  }

  List<Widget> _programs() {
    final todays = db.events
        .where((e) => DateUtils.isSameDay(e.date, kToday))
        .toList();
    final others = db.events
        .where((e) => !DateUtils.isSameDay(e.date, kToday))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return [
      const OfflineBanner(),
      const SectionTitle("Today's programs"),
      if (todays.isEmpty)
        const EmptyState(
          icon: Icons.event_busy_rounded,
          color: YouthTheme.blue,
          title: 'No programs today',
          subtitle: 'There are currently no scheduled activities.',
        )
      else
        CardGrid(minWidth: 460, children: [for (final e in todays) _programTile(e)]),
      const SectionTitle('Other programs'),
      if (others.isEmpty)
        const EmptyState(
          icon: Icons.explore_rounded,
          color: YouthTheme.purple,
          title: 'Nothing else scheduled',
          subtitle: 'Create an event to add it to the calendar.',
        )
      else
        CardGrid(minWidth: 460, children: [for (final e in others) _programTile(e)]),
    ];
  }

  List<Widget> _alerts() {
    final alertKids = todaysAlertKids();
    final alertIds = alertKids.map((s) => s.id).toSet();
    final others = db.students
        .where((s) => s.allergies.isNotEmpty && !alertIds.contains(s.id))
        .toList();

    return [
      const OfflineBanner(),
      const SectionTitle("Today's alerts"),
      if (alertKids.isEmpty)
        const EmptyState(
          icon: Icons.verified_user_rounded,
          title: 'All clear!',
          subtitle: "No medical alerts for today's students.",
        )
      else
        CardGrid(
          minWidth: 420,
          children: [
            for (final s in alertKids)
              AlertStudentTile(
                student: s,
                onTap: () => showStudentDetails(context, s, viewer: UserRole.staff),
              ),
          ],
        ),
      if (others.isNotEmpty) ...[
        const SectionTitle('Other students with alerts'),
        CardGrid(
          minWidth: 420,
          children: [
            for (final s in others)
              StudentCard(
                student: s,
                subtitle: 'Not in a program today',
                onTap: () => showStudentDetails(context, s, viewer: UserRole.staff),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _messages() {
    return [
      const OfflineBanner(),
      SectionTitle('Family messages', trailing: Pill('${db.messages.length}', color: YouthTheme.blue)),
      if (db.messages.isEmpty)
        EmptyState(
          icon: Icons.mark_email_read_rounded,
          title: 'No new messages',
          subtitle: 'Family messages will appear here.',
          action: OutlinedButton.icon(
            onPressed: _message,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Message families'),
          ),
        ),
      for (final m in db.messages) MessageTile(m),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, key, children) = switch (widget.section) {
      StaffSection.dashboard => (
          'Staff dashboard',
          "Today's overview · ${fmtLongDate(kToday)}",
          NavKey.home,
          _dashboard(),
        ),
      StaffSection.programs => (
          'Programs',
          'Take attendance and manage pickups',
          NavKey.programs,
          _programs(),
        ),
      StaffSection.alerts => (
          'Safety alerts',
          'Medical alerts for the students you supervise',
          NavKey.alerts,
          _alerts(),
        ),
      StaffSection.messages => (
          'Messages',
          'Conversations with families',
          NavKey.messages,
          _messages(),
        ),
    };

    final isMessages = widget.section == StaffSection.messages;

    return AppShell(
      title: title,
      subtitle: subtitle,
      current: key,
      primaryLabel: isMessages ? 'New message' : 'Create event',
      primaryIcon: isMessages ? Icons.send_rounded : Icons.add_rounded,
      onPrimary: isMessages ? _message : () => _go(const EditEventScreen()),
      child: PageList(children: children),
    );
  }
}