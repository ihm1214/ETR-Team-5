import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';
import 'edit_event_screen.dart';

class DirectorHomeScreen extends StatefulWidget {
  const DirectorHomeScreen({super.key, this.section = DirectorSection.overview});

  final DirectorSection section;

  @override
  State<DirectorHomeScreen> createState() => _DirectorHomeScreenState();
}

class _DirectorHomeScreenState extends State<DirectorHomeScreen> {
  String _q = '';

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
    await showMessageDialog(context, 'Director');
    if (mounted) setState(() {});
  }

  Widget _viewAll(DirectorSection section) => TextButton(
        onPressed: () => goTo(context, DirectorHomeScreen(section: section)),
        child: const Text('View all'),
      );

  Widget _eventTile(ProgramEvent e) {
    final progress = e.capacity <= 0
        ? 0.0
        : (e.enrolled.length / e.capacity).clamp(0.0, 1.0).toDouble();
    final full = e.enrolled.length >= e.capacity;
    final color = full ? YouthTheme.orange : YouthTheme.purple;

    return Panel(
      onTap: () => _go(EditEventScreen(event: e)),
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
                    if (full) ...[
                      const SizedBox(width: 8),
                      Pill('FULL', color: color),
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
                  '${e.enrolled.length}/${e.capacity} enrolled',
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
          const Icon(Icons.edit_rounded, color: YouthTheme.muted, size: 20),
        ],
      ),
    );
  }

  Widget _missingTile(Student s) {
    return Panel(
      onTap: () => showStudentDetails(context, s, viewer: UserRole.director),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const IconTile(Icons.description_rounded, color: YouthTheme.orange, size: 44),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.name,
                  style: const TextStyle(
                    color: YouthTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Missing: ${s.missingForms.join(", ")}',
                  style: const TextStyle(color: YouthTheme.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: YouthTheme.muted),
        ],
      ),
    );
  }

  List<Widget> _overview() {
    final total = db.students.length;
    final present = db.students.where((s) => s.present).length;
    final missing = db.students.where((s) => s.missingForms.isNotEmpty).toList();

    final formsDone = db.students.fold<int>(
      0,
      (a, s) => a + s.forms.values.where((v) => v).length,
    );
    final formsAll = db.students.fold<int>(0, (a, s) => a + s.forms.length);
    final pct = formsAll == 0 ? 0 : (100 * formsDone / formsAll).round();

    final upcoming = [...db.events]..sort((a, b) => a.date.compareTo(b.date));

    return [
      const OfflineBanner(),
      const HeroBanner(
        icon: Icons.admin_panel_settings_rounded,
        eyebrow: 'Administration',
        title: 'Program overview',
        subtitle: 'Manage enrollment, programs, and student information.',
        gradient: LinearGradient(
          colors: [Color(0xFF172554), Color(0xFF4F46C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      const SectionTitle('Enrollment overview'),
      CardGrid(
        minWidth: 200,
        runSpacing: 16,
        children: [
          StatCard(
            icon: Icons.people_alt_rounded,
            label: 'Students',
            value: '$total',
            color: YouthTheme.purple,
          ),
          StatCard(
            icon: Icons.event_note_rounded,
            label: 'Programs',
            value: '${db.events.length}',
            color: YouthTheme.green,
          ),
          StatCard(
            icon: Icons.check_circle_rounded,
            label: 'Present now',
            value: '$present',
            color: YouthTheme.orange,
            caption: total == 0 ? null : '$present of $total students',
          ),
          StatCard(
            icon: Icons.assignment_turned_in_rounded,
            label: 'Form completion',
            value: '$pct%',
            color: YouthTheme.blue,
            caption: '$formsDone of $formsAll forms',
          ),
        ],
      ),
      TwoCol(
        left: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Alerts requiring action'),
            if (missing.isEmpty)
              const EmptyState(
                icon: Icons.check_circle_rounded,
                title: 'Everything is up to date!',
                subtitle: 'No missing forms to review.',
              ),
            for (final s in missing) _missingTile(s),
          ],
        ),
        right: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Data reports'),
            Panel(
              child: Column(
                children: [
                  ProgressRow(
                    label: 'Student attendance',
                    valueText: '$present / $total',
                    progress: total == 0 ? 0 : present / total,
                    color: YouthTheme.purple,
                  ),
                  const SizedBox(height: 22),
                  ProgressRow(
                    label: 'Form completion',
                    valueText: '$pct%',
                    progress: pct / 100,
                    color: YouthTheme.teal,
                    caption: '$formsDone of $formsAll forms completed',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SectionTitle('Upcoming programs', trailing: _viewAll(DirectorSection.programs)),
      CardGrid(
        minWidth: 460,
        children: [for (final e in upcoming.take(4)) _eventTile(e)],
      ),
    ];
  }

  List<Widget> _programs() {
    final events = [...db.events]..sort((a, b) => a.date.compareTo(b.date));

    return [
      const OfflineBanner(),
      SectionTitle('Programs & events', trailing: Pill('${events.length} total', color: YouthTheme.purple)),
      if (events.isEmpty)
        EmptyState(
          icon: Icons.event_busy_rounded,
          color: YouthTheme.purple,
          title: 'No programs yet',
          subtitle: 'Create your first event to get started.',
          action: FilledButton.icon(
            onPressed: () => _go(const EditEventScreen()),
            icon: const Icon(Icons.add_rounded, size: 19),
            label: const Text('Create new event'),
          ),
        )
      else
        CardGrid(minWidth: 460, children: [for (final e in events) _eventTile(e)]),
    ];
  }

  List<Widget> _students() {
    final list = db.students
        .where((s) => s.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();

    return [
      const OfflineBanner(),
      TextField(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search_rounded),
          hintText: 'Search students',
        ),
        onChanged: (v) => setState(() => _q = v),
      ),
      SectionTitle('Student profiles', trailing: Pill('${list.length}', color: YouthTheme.blue)),
      if (list.isEmpty)
        const EmptyState(
          icon: Icons.person_search_rounded,
          color: YouthTheme.blue,
          title: 'No students found',
          subtitle: 'Try a different name.',
        )
      else
        CardGrid(
          minWidth: 460,
          children: [
            for (final s in list)
              StudentCard(
                student: s,
                subtitle: s.directorNote.isEmpty ? null : 'Note: ${s.directorNote}',
                trailing: const Icon(Icons.chevron_right_rounded, color: YouthTheme.muted),
                onTap: () => showStudentDetails(context, s, viewer: UserRole.director),
              ),
          ],
        ),
    ];
  }

  List<Widget> _messages() {
    return [
      const OfflineBanner(),
      SectionTitle('Messages', trailing: Pill('${db.messages.length}', color: YouthTheme.blue)),
      if (db.messages.isEmpty)
        EmptyState(
          icon: Icons.mark_email_read_rounded,
          title: 'No messages yet',
          subtitle: 'Messages from families and staff will appear here.',
          action: OutlinedButton.icon(
            onPressed: _message,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Send message'),
          ),
        ),
      for (final m in db.messages) MessageTile(m),
    ];
  }

  List<Widget> _activity() {
    final lines = db.auditLog.take(25).toList();

    return [
      const OfflineBanner(),
      const SectionTitle('Recent activity'),
      if (lines.isEmpty)
        const EmptyState(
          icon: Icons.history_rounded,
          color: YouthTheme.purple,
          title: 'No activity recorded yet',
          subtitle: 'Sign-ins, check-ins and edits will be listed here.',
        )
      else
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              for (var i = 0; i < lines.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: i == lines.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: YouthTheme.border)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: YouthTheme.purple.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(color: YouthTheme.purple, width: 2),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          lines[i],
                          style: const TextStyle(
                            fontSize: 13,
                            color: YouthTheme.text,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, key, children) = switch (widget.section) {
      DirectorSection.overview => (
          'Director overview',
          'Program-wide snapshot · ${fmtLongDate(kToday)}',
          NavKey.home,
          _overview(),
        ),
      DirectorSection.programs => (
          'Programs',
          'Create and manage events',
          NavKey.programs,
          _programs(),
        ),
      DirectorSection.students => (
          'Students',
          'Profiles, alerts and director notes',
          NavKey.students,
          _students(),
        ),
      DirectorSection.messages => (
          'Messages',
          'Conversations with families and staff',
          NavKey.messages,
          _messages(),
        ),
      DirectorSection.activity => (
          'Activity log',
          'A record of who did what',
          NavKey.activity,
          _activity(),
        ),
    };

    final isMessages = widget.section == DirectorSection.messages;

    return AppShell(
      title: title,
      subtitle: subtitle,
      current: key,
      primaryLabel: isMessages ? 'Send message' : 'Create event',
      primaryIcon: isMessages ? Icons.send_rounded : Icons.add_rounded,
      onPrimary: isMessages ? _message : () => _go(const EditEventScreen()),
      child: PageList(children: children),
    );
  }
}