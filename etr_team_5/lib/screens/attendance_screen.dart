import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.event});
  final ProgramEvent event;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String _q = '';

  void _snack(String msg, VoidCallback onUndo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 30), // 30-second undo window
        content: Text(msg),
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ));
  }

  void _checkIn(Student s, bool value) {
    setState(() => s.present = value);
    db.log('Instructor', '${value ? "checked in" : "marked absent"} ${s.name}');
    _snack('${s.name} ${value ? "checked in" : "marked absent"}', () {
      s.present = !value;
      db.log('Instructor', 'undid change for ${s.name}');
      if (mounted) setState(() {});
    });
  }

  Future<void> _pickup(Student s) async {
    String? choice;
    var idOk = false;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          final notOnList = choice == 'OTHER';
          return AlertDialog(
            titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
            title: Row(
              children: [
                Avatar(s.name, size: 42),
                const SizedBox(width: 12),
                Expanded(child: Text('Pickup: ${s.name}')),
              ],
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (s.allergies.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [for (final a in s.allergies) AlertBadge(a)],
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'Who is picking up?',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: YouthTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final p in [...s.approvedPickup, 'OTHER'])
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: choice == p
                              ? YouthTheme.purple.withValues(alpha: 0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: choice == p ? YouthTheme.purple : YouthTheme.border,
                            width: choice == p ? 1.6 : 1,
                          ),
                        ),
                        child: ListTile(
                          dense: true,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          leading: Icon(
                            choice == p
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            color: choice == p ? YouthTheme.purple : YouthTheme.muted,
                          ),
                          title: Text(
                            p == 'OTHER' ? 'Someone else (not on list)' : p,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          onTap: () => setD(() => choice = p),
                        ),
                      ),
                    const SizedBox(height: 4),
                    if (notOnList)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEEE),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFFD4D4)),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.front_hand_rounded, color: Color(0xFFD94B4B), size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'STOP: this person is not approved. Do NOT release the child. Call a guardian or the director.',
                                style: TextStyle(
                                  color: Color(0xFFB8323D),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text(
                          'Photo ID checked',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        value: idOk,
                        onChanged: (v) => setD(() => idOk = v ?? false),
                      ),
                  ],
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
                onPressed: (choice != null && !notOnList && idOk)
                    ? () => Navigator.pop(ctx, choice)
                    : null,
                child: const Text('Confirm sign-out'),
              ),
            ],
          );
        },
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      s.pickedUpBy = result;
      s.present = false;
    });
    db.log('Instructor', '${s.name} picked up by $result (ID checked)');
    _snack('${s.name} signed out to $result', () {
      s.pickedUpBy = null;
      s.present = true;
      db.log('Instructor', 'undid pickup for ${s.name}');
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final roster = db.students
        .where((s) =>
            widget.event.enrolled.contains(s.id) &&
            s.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    final checkedIn = roster.where((s) => s.present).length;
    final pickedUp = roster.where((s) => s.pickedUpBy != null).length;

    return AppShell(
      title: '${widget.event.name} attendance',
      subtitle: '${fmtLongDate(widget.event.date)} · ${widget.event.time}',
      current: NavKey.programs,
      child: PageList(
        maxWidth: 960,
        children: [
          const OfflineBanner(),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProgressRow(
                  label: 'Attendance progress',
                  valueText: '$checkedIn/${roster.length}',
                  progress: roster.isEmpty ? 0 : checkedIn / roster.length,
                  color: YouthTheme.purple,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Pill(
                      '${roster.length - checkedIn} not checked in',
                      color: YouthTheme.orange,
                      icon: Icons.hourglass_bottom_rounded,
                    ),
                    Pill(
                      '$checkedIn present',
                      color: YouthTheme.green,
                      icon: Icons.check_circle_rounded,
                    ),
                    if (pickedUp > 0)
                      Pill(
                        '$pickedUp picked up',
                        color: YouthTheme.blue,
                        icon: Icons.logout_rounded,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search students',
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
          const SectionTitle('Roster'),
          for (final s in roster)
            StudentCard(
              student: s,
              subtitle: s.pickedUpBy != null
                  ? 'Picked up by ${s.pickedUpBy}'
                  : (s.present ? 'Present' : 'Not checked in'),
              onTap: () => showStudentDetails(
                context,
                s,
                viewer: UserRole.staff,
                onPickup: s.pickedUpBy == null ? () => _pickup(s) : null,
              ),
              trailing: s.pickedUpBy != null
                  ? const Icon(Icons.check_circle_rounded, color: YouthTheme.green)
                  : Switch(value: s.present, onChanged: (v) => _checkIn(s, v)),
            ),
          if (roster.isEmpty)
            const EmptyState(
              icon: Icons.person_search_rounded,
              color: YouthTheme.blue,
              title: 'No students found',
              subtitle: 'Try a different name.',
            ),
        ],
      ),
    );
  }
}