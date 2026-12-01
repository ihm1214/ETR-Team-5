
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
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
    final mine = db.events
        .where((e) => e.enrolled.contains(_s.id))
        .toList();

    final others = db.events
        .where((e) => !e.enrolled.contains(_s.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore activities'),
        actions: const [OnlineToggle()],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const OfflineBanner(),

          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: YouthTheme.blueGradient,
              borderRadius: BorderRadius.all(Radius.circular(21)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.celebration_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Discover something new!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Find exciting activities and programs for ${_s.name}.',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_available,
                        color: Colors.white,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${mine.length} activities joined',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SectionTitle('Your registered activities'),

          if (mine.isEmpty)
            const _EventEmptyState(
              icon: Icons.event_note_rounded,
              title: 'Nothing scheduled yet',
              subtitle: 'Explore the available activities below and sign up!',
            ),

          for (final e in mine)
            _EventCard(
              event: e,
              enrolled: true,
              onAction: () => _toggle(e, false),
            ),

          const SectionTitle('Explore other activities'),

          if (others.isEmpty)
            const _EventEmptyState(
              icon: Icons.explore_outlined,
              title: 'You are all caught up!',
              subtitle: 'There are no additional activities available.',
            ),

          for (final e in others)
            _EventCard(
              event: e,
              enrolled: false,
              onAction: () => _toggle(e, true),
            ),

          const SizedBox(height: 20),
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

    final accent = enrolled
        ? YouthTheme.green
        : YouthTheme.purple;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 8,
            decoration: BoxDecoration(
              gradient: enrolled
                  ? YouthTheme.tealGradient
                  : YouthTheme.primaryGradient,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: enrolled
                            ? const Color(0xFFE3F7EF)
                            : const Color(0xFFEDEAFF),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        enrolled
                            ? Icons.check_circle_rounded
                            : Icons.local_activity_rounded,
                        color: accent,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        event.name,
                        style: const TextStyle(
                          color: YouthTheme.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (enrolled)
                      _StatusPill(
                        text: 'REGISTERED',
                        color: YouthTheme.green,
                      )
                    else if (closed)
                      _StatusPill(
                        text: 'CLOSED',
                        color: YouthTheme.coral,
                      )
                    else if (full)
                      _StatusPill(
                        text: 'FULL',
                        color: YouthTheme.orange,
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                _EventDetail(
                  icon: Icons.calendar_month_rounded,
                  text: fmtDate(event.date),
                ),

                const SizedBox(height: 9),

                _EventDetail(
                  icon: Icons.access_time_rounded,
                  text: event.time,
                ),

                const SizedBox(height: 9),

                _EventDetail(
                  icon: Icons.location_on_outlined,
                  text: event.location,
                ),

                if (event.description.isNotEmpty) ...[
                  const SizedBox(height: 13),
                  Text(
                    event.description,
                    style: const TextStyle(
                      color: YouthTheme.muted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],

                const SizedBox(height: 16),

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
                    backgroundColor: const Color(0xFFECEEF5),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),

                const SizedBox(height: 16),

                if (enrolled)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Icons.remove_circle_outline),
                      label: const Text('Withdraw registration'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: YouthTheme.coral,
                        side: const BorderSide(
                          color: Color(0xFFFFD2D0),
                        ),
                      ),
                    ),
                  )
                else if (closed)
                  const SizedBox(
                    width: double.infinity,
                    child: _StatusMessage(
                      text: 'Registration deadline has passed.',
                    ),
                  )
                else if (full)
                  const SizedBox(
                    width: double.infinity,
                    child: _StatusMessage(
                      text: 'This activity has reached capacity.',
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onAction,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Register for this activity'),
                      style: FilledButton.styleFrom(
                        backgroundColor: YouthTheme.purple,
                      ),
                    ),
                  ),

                if (!enrolled) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Sign-up deadline: ${fmtDate(event.deadline)}',
                    style: const TextStyle(
                      color: YouthTheme.muted,
                      fontSize: 11,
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
  const _EventDetail({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: YouthTheme.blue,
          size: 17,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: YouthTheme.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.text,
    required this.color,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: YouthTheme.muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EventEmptyState extends StatelessWidget {
  const _EventEmptyState({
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
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              icon,
              size: 38,
              color: YouthTheme.purple,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: YouthTheme.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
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
