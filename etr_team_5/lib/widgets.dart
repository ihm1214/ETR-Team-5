
import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'models.dart';
import 'app_theme.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// Prevents submissions while offline.
bool requireOnline(BuildContext context) {
  if (db.online.value) return true;

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'You are offline. Your draft remains on screen. Reconnect to continue.',
      ),
    ),
  );

  return false;
}

/// Simulated internet connection toggle.
class OnlineToggle extends StatelessWidget {
  const OnlineToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: db.online,
      builder: (context, on, _) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: IconButton(
          tooltip: on ? 'Online - tap to go offline' : 'Offline - tap to reconnect',
          style: IconButton.styleFrom(
            backgroundColor: on
                ? const Color(0xFFE2F7EF)
                : const Color(0xFFFFE8E8),
          ),
          icon: Icon(
            on ? Icons.wifi_rounded : Icons.wifi_off_rounded,
            color: on ? YouthTheme.green : YouthTheme.coral,
          ),
          onPressed: () => db.online.value = !on,
        ),
      ),
    );
  }
}

/// Colorful offline status banner.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: db.online,
      builder: (context, on, _) {
        if (on) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0E5),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFFFD5B2)),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                color: Color(0xFFD97724),
              ),
              SizedBox(width: 11),
              Expanded(
                child: Text(
                  'You are offline. Showing saved data. Reconnect to submit changes.',
                  style: TextStyle(
                    color: Color(0xFF995016),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Color-coded alert badge.
class AlertBadge extends StatelessWidget {
  const AlertBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9E8),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 14,
            color: Color(0xFFE34D59),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFB8323D),
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Colorful section heading.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 21,
            decoration: BoxDecoration(
              color: YouthTheme.purple,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Colorful student profile card.
class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.student,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Student student;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  gradient: YouthTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  student.name.isEmpty
                      ? '?'
                      : student.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        color: YouthTheme.navy,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: YouthTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (student.allergies.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        children: [
                          for (final a in student.allergies)
                            AlertBadge(a),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Student form completion card.
class FormProgressBanner extends StatelessWidget {
  const FormProgressBanner({
    super.key,
    required this.student,
  });

  final Student student;

  @override
  Widget build(BuildContext context) {
    final total = student.forms.length;
    final missing = student.missingForms;
    final completed = total - missing.length;
    final progress = total == 0 ? 1.0 : completed / total;

    if (missing.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: YouthTheme.tealGradient,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 28,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All forms completed!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    'Your registration is up to date.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0E1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: YouthTheme.orange,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Registration progress',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text(
                  '$completed/$total',
                  style: const TextStyle(
                    color: YouthTheme.purple,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: const Color(0xFFEDEAF7),
                valueColor: const AlwaysStoppedAnimation(
                  YouthTheme.purple,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${missing.length} form(s) still need attention:',
              style: const TextStyle(
                color: YouthTheme.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final form in missing)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE9E8),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      form,
                      style: const TextStyle(
                        color: Color(0xFFB8323D),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// New message dialog.
Future<void> showMessageDialog(
  BuildContext context,
  String from,
) async {
  final c = TextEditingController();

  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(
            Icons.mark_email_unread_rounded,
            color: YouthTheme.purple,
          ),
          SizedBox(width: 10),
          Text('New message'),
        ],
      ),
      content: TextField(
        controller: c,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'Write your message here...',
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(ctx, true),
          icon: const Icon(Icons.send_rounded, size: 17),
          label: const Text('Send'),
        ),
      ],
    ),
  );

  if (send == true && c.text.trim().isNotEmpty) {
    if (!context.mounted) return;
    if (!requireOnline(context)) return;

    db.messages.insert(
      0,
      Message(
        from: from,
        text: c.text.trim(),
        sent: kToday,
      ),
    );

    db.log(from, 'sent a message');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message sent successfully!')),
    );
  }

  c.dispose();
}

/// Student details bottom sheet.
void showStudentDetails(
  BuildContext context,
  Student s, {
  required UserRole viewer,
  VoidCallback? onPickup,
}) {
  Widget heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: YouthTheme.navy,
        ),
      ),
    );
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(25),
      ),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(ctx).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE1EB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: YouthTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    s.name.isEmpty ? '?' : s.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    s.name,
                    style: Theme.of(ctx).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),

            if (viewer == UserRole.director)
              Text('Date of birth: ${s.dob}'),

            heading('Medical alerts'),

            if (s.allergies.isEmpty)
              const Text('No allergy alerts')
            else
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final a in s.allergies)
                    AlertBadge('Allergy: $a'),
                ],
              ),

            heading('Emergency contacts'),

            for (final c in s.emergencyContacts)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.phone_outlined,
                  color: YouthTheme.blue,
                ),
                title: Text(c),
              ),

            heading('Approved pickup'),

            for (final p in s.approvedPickup)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.verified_user_outlined,
                  color: YouthTheme.green,
                ),
                title: Text(p),
              ),

            heading('Missing forms'),

            Text(
              s.missingForms.isEmpty
                  ? 'All forms completed'
                  : s.missingForms.join(', '),
            ),

            if (viewer == UserRole.director) ...[
              heading('Director note'),
              TextFormField(
                initialValue: s.directorNote,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add an administrative note...',
                ),
                onChanged: (v) {
                  s.directorNote = v;
                  db.log('Director', 'edited note for ${s.name}');
                },
              ),
            ],

            if (onPickup != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Pickup / sign out'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onPickup();
                  },
                ),
              ),
            ],

            const SizedBox(height: 15),
          ],
        ),
      ),
    ),
  );
}
