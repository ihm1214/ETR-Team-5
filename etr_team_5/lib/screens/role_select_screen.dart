import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../auth.dart';
import '../mock_data.dart';
import '../models.dart';
import '../widgets.dart';
import 'login_screen.dart';

void signOut(BuildContext context) {
  auth.logout();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const RoleSelectScreen()),
    (r) => false,
  );
}

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  IconData _icon(UserRole r) => switch (r) {
        UserRole.family => Icons.family_restroom_rounded,
        UserRole.staff => Icons.badge_rounded,
        UserRole.director => Icons.admin_panel_settings_rounded,
      };

  Color _color(UserRole r) => switch (r) {
        UserRole.family => YouthTheme.purple,
        UserRole.staff => YouthTheme.teal,
        UserRole.director => YouthTheme.blue,
      };

  String _blurb(UserRole r) => switch (r) {
        UserRole.family =>
          'View schedules, register for activities and manage your child\'s information.',
        UserRole.staff =>
          'Take attendance, manage safe pickup and see today\'s safety alerts.',
        UserRole.director =>
          'Oversee programs, enrollment, forms and program-wide reports.',
      };

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Choose how you would like to sign in.',
      footer: Column(
        children: [
          TextButton.icon(
            onPressed: () async {
              await db.resetDemo();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo data reset')),
                );
              }
            },
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Reset demo data'),
          ),
          const SizedBox(height: 6),
          const Text(
            'Customer support: support@example.org · 555-0100',
            textAlign: TextAlign.center,
            style: TextStyle(color: YouthTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 3),
          const Text(
            'Version 0.0.2',
            style: TextStyle(color: YouthTheme.muted, fontSize: 12),
          ),
        ],
      ),
      child: Column(
        children: [
          for (final r in UserRole.values)
            Panel(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => LoginScreen(role: r)),
              ),
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  IconTile(_icon(r), color: _color(r), size: 54),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.label} login',
                          style: const TextStyle(
                            color: YouthTheme.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _blurb(r),
                          style: const TextStyle(
                            color: YouthTheme.muted,
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, color: YouthTheme.muted),
                ],
              ),
            ),
        ],
      ),
    );
  }
}