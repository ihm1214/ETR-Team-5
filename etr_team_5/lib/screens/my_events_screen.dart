import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  final Student _s = db.myChild;

  void _toggle(ProgramEvent e, bool join) {
    if (!requireOnline(context)) return;

    if (join && e.enrolled.length >= e.capacity) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sorry, this event is full.')),
      );
      return;
    }

    setState(() {
      if (join) {
        e.enrolled.add(_s.id);
      } else {
        e.enrolled.remove(_s.id);
      }
    });

    db.log(
      'Parent',
      '${join ? "signed up for" : "withdrew from"} ${e.name}',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          join
              ? 'Successfully registered for ${e.name}!'
              : 'You withdrew from ${e.name}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mine = db.events.where((e) => e.enrolled.contains(_s.id)).toList();

    final others = db.events.where((e) => !e.enrolled.contains(_s.id)).toList();

    return AppShell(
      title: 'Explore activities',
      subtitle: 'Programs for ${_s.name}',
      current: NavKey.activities,
      child: PageList(
        children: [
          const OfflineBanner(),

          HeroBanner(
            icon: Icons.celebration_rounded,
            eyebrow: 'Activities',
            title: 'Discover something new!',
            subtitle: 'Find exciting activities and programs for ${_s.name}.',
            gradient: YouthTheme.blueGradient,
            footer: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.event_available_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${mine.length} activities joined',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SectionTitle('Your registered activities'),

          if (mine.isEmpty)
            const EmptyState(
              icon: Icons.event_note_rounded,
              color: YouthTheme.purple,
              title: 'Nothing scheduled yet',
              subtitle: 'Explore the available activities below and sign up!',
            )
          else
            CardGrid(
              minWidth: 440,
              children: [
                for (final e in mine)
                  _EventCard(
                    event: e,
                    enrolled: true,
                    onAction: () => _toggle(e, false),
                  ),
              ],
            ),

          const SectionTitle('Explore other activities'),

          if (others.isEmpty)
            const EmptyState(
              icon: Icons.explore_rounded,
              color: YouthTheme.purple,
              title: 'You are all caught up!',
              subtitle: 'There are no additional activities available.',
            )
          else
            CardGrid(
              minWidth: 440,
              children: [
                for (final e in others)
                  _EventCard(
                    event: e,
                    enrolled: false,
                    onAction: () => _toggle(e, true),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.enrolled,
    required this.onAction,
  });

  final ProgramEvent event;
  final bool enrolled;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final full = event.enrolled.length >= event.capacity;
    final closed = event.deadline.isBefore(kToday);

    final percent = event.capacity <= 0
        ? 0.0
        : (event.enrolled.length / event.capacity).clamp(0.0, 1.0).toDouble();

    final accent = enrolled ? YouthTheme.green : YouthTheme.purple;

    return Panel(
      padding: EdgeInsets.zero,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 6,
            decoration: BoxDecoration(
              gradient: enrolled ? YouthTheme.tealGradient : YouthTheme.primaryGradient,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconTile(
                      enrolled
                          ? Icons.check_circle_rounded
                          : Icons.local_activity_rounded,
                      color: accent,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        event.name,
                        style: const TextStyle(
                          color: YouthTheme.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    if (enrolled)
                      const Pill('REGISTERED', color: YouthTheme.green)
                    else if (closed)
                      const Pill('CLOSED', color: YouthTheme.coral)
                    else if (full)
                      const Pill('FULL', color: YouthTheme.orange),
                  ],
                ),
                const SizedBox(height: 16),
                _EventDetail(
                  icon: Icons.calendar_month_rounded,
                  text: fmtLongDate(event.date),
                ),
                const SizedBox(height: 9),
                _EventDetail(
                  icon: Icons.access_time_rounded,
                  text: event.time,
                ),
                const SizedBox(height: 9),
                _EventDetail(
                  icon: Icons.location_on_rounded,
                  text: event.location,
                ),
                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    event.description,
                    style: const TextStyle(
                      color: YouthTheme.muted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Enrollment capacity',
                      style: TextStyle(
                        color: YouthTheme.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '${event.enrolled.length}/${event.capacity} spots',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 8,
                    backgroundColor: accent.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
                const SizedBox(height: 18),
                if (enrolled)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                      label: const Text('Withdraw registration'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: YouthTheme.coral,
                        side: const BorderSide(color: Color(0xFFFFD2D0)),
                      ),
                    ),
                  )
                else if (closed)
                  const SizedBox(
                    width: double.infinity,
                    child: _StatusMessage(text: 'Registration deadline has passed.'),
                  )
                else if (full)
                  const SizedBox(
                    width: double.infinity,
                    child: _StatusMessage(text: 'This activity has reached capacity.'),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      label: const Text('Register for this activity'),
                    ),
                  ),
                if (!enrolled) ...[
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      'Sign-up deadline: ${fmtDate(event.deadline)}',
                      style: const TextStyle(color: YouthTheme.muted, fontSize: 11.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventDetail extends StatelessWidget {
  const _EventDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: YouthTheme.blue, size: 17),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: YouthTheme.text,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F9),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: YouthTheme.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}