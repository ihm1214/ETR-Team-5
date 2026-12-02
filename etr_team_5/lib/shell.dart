import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'auth.dart';
import 'mock_data.dart';
import 'models.dart';
import 'widgets.dart';
import 'screens/director_home_screen.dart';
import 'screens/edit_event_screen.dart';
import 'screens/edit_student_screen.dart';
import 'screens/family_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_events_screen.dart';
import 'screens/role_select_screen.dart';
import 'screens/staff_home_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Navigation model
// ─────────────────────────────────────────────────────────────────────────────

/// Which item of the sidebar a screen belongs to.
enum NavKey {
  home,
  activities,
  profile,
  programs,
  alerts,
  students,
  messages,
  activity,
  create,
}

enum StaffSection { dashboard, programs, alerts, messages }

enum DirectorSection { overview, programs, students, messages, activity }

/// Bump this after data changes made outside a screen (for example a message
/// sent from the sidebar) so open screens can refresh themselves.
final ValueNotifier<int> dataTick = ValueNotifier<int>(0);

class _Nav {
  _Nav(
    this.key,
    this.label,
    this.icon,
    this.page, {
    this.bottom = true,
    this.badge,
  });

  final NavKey key;
  final String label;
  final IconData icon;
  final Widget Function() page;
  final bool bottom; // shown in the mobile bottom bar
  final int Function()? badge;
}

class _Act {
  _Act(this.label, this.icon, this.run);

  final String label;
  final IconData icon;
  final Future<void> Function(BuildContext) run;
}

/// Students enrolled in today's programs who have a medical alert.
List<Student> todaysAlertKids() {
  final ids = {
    for (final e in db.events.where((e) => DateUtils.isSameDay(e.date, kToday)))
      ...e.enrolled,
  };
  return db.students
      .where((s) => ids.contains(s.id) && s.allergies.isNotEmpty)
      .toList();
}

List<_Nav> _navFor(UserRole role) => switch (role) {
      UserRole.family => [
          _Nav(NavKey.home, 'Home', Icons.home_rounded, () => const FamilyHomeScreen()),
          _Nav(NavKey.activities, 'Activities', Icons.event_available_rounded,
              () => const MyEventsScreen()),
          _Nav(NavKey.profile, 'My child', Icons.child_care_rounded,
              () => const EditStudentScreen()),
        ],
      UserRole.staff => [
          _Nav(NavKey.home, 'Dashboard', Icons.dashboard_rounded, () => const StaffHomeScreen()),
          _Nav(NavKey.programs, 'Programs', Icons.event_note_rounded,
              () => const StaffHomeScreen(section: StaffSection.programs)),
          _Nav(NavKey.alerts, 'Safety alerts', Icons.health_and_safety_rounded,
              () => const StaffHomeScreen(section: StaffSection.alerts),
              badge: () => todaysAlertKids().length),
          _Nav(NavKey.messages, 'Messages', Icons.forum_rounded,
              () => const StaffHomeScreen(section: StaffSection.messages),
              badge: () => db.messages.length),
          _Nav(NavKey.create, 'Create event', Icons.add_circle_outline_rounded,
              () => const EditEventScreen(),
              bottom: false),
        ],
      UserRole.director => [
          _Nav(NavKey.home, 'Overview', Icons.dashboard_rounded,
              () => const DirectorHomeScreen()),
          _Nav(NavKey.programs, 'Programs', Icons.event_note_rounded,
              () => const DirectorHomeScreen(section: DirectorSection.programs)),
          _Nav(NavKey.students, 'Students', Icons.groups_rounded,
              () => const DirectorHomeScreen(section: DirectorSection.students)),
          _Nav(NavKey.messages, 'Messages', Icons.forum_rounded,
              () => const DirectorHomeScreen(section: DirectorSection.messages),
              badge: () => db.messages.length),
          _Nav(NavKey.activity, 'Activity log', Icons.history_rounded,
              () => const DirectorHomeScreen(section: DirectorSection.activity),
              bottom: false),
          _Nav(NavKey.create, 'Create event', Icons.add_circle_outline_rounded,
              () => const EditEventScreen(),
              bottom: false),
        ],
    };

List<_Act> _actionsFor(UserRole role) => switch (role) {
      UserRole.family => [
          _Act('Message staff', Icons.send_rounded, (c) async {
            if (auth.children.isEmpty) return;
            await showMessageDialog(c, 'Parent of ${db.myChild.name}');
          }),
        ],
      UserRole.staff => [
          _Act('Message families', Icons.send_rounded,
              (c) => showMessageDialog(c, 'Staff')),
        ],
      UserRole.director => [
          _Act('Send message', Icons.send_rounded,
              (c) => showMessageDialog(c, 'Director')),
        ],
    };

String _portalLabel(UserRole r) => switch (r) {
      UserRole.family => 'Family Portal',
      UserRole.staff => 'Staff Portal',
      UserRole.director => 'Administration',
    };

// ─────────────────────────────────────────────────────────────────────────────
// Route helpers
// ─────────────────────────────────────────────────────────────────────────────

Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );

/// Replaces the whole navigation stack with [page].
void goTo(BuildContext context, Widget page) {
  Navigator.of(context).pushAndRemoveUntil(fadeRoute(page), (r) => false);
}

/// Pops if there is something to go back to; otherwise goes to the user's home.
void closeOrHome(BuildContext context) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
    return;
  }
  final role = auth.current?.role;
  if (role == null) {
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RoleSelectScreen()),
      (r) => false,
    );
    return;
  }
  goTo(context, homeFor(role));
}

void _openNav(BuildContext context, _Nav n, NavKey current) {
  if (n.key == current && !Navigator.of(context).canPop()) return;
  goTo(context, n.page());
}

// ─────────────────────────────────────────────────────────────────────────────
// Scrolling page body
// ─────────────────────────────────────────────────────────────────────────────

/// A scrolling column that stays centered and readable on very wide screens.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children, this.maxWidth = 1120});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final gutter = w >= 760 ? 32.0 : 16.0;
        final side = w > maxWidth + gutter * 2 ? (w - maxWidth) / 2 : gutter;
        return ListView(
          padding: EdgeInsets.fromLTRB(side, 24, side, w < 760 ? 100 : 56),
          children: children,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// The app shell: sidebar + top bar (+ bottom bar on phones)
// ─────────────────────────────────────────────────────────────────────────────

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.current,
    required this.child,
    this.subtitle,
    this.primaryLabel,
    this.primaryIcon = Icons.add_rounded,
    this.onPrimary,
  });

  final String title;
  final String? subtitle;
  final NavKey current;
  final Widget child;
  final String? primaryLabel;
  final IconData primaryIcon;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final role = auth.current?.role ?? UserRole.family;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final narrow = w < 760;
        final full = w >= 1100;

        final navs = _navFor(role);
        final bottom = navs.where((n) => n.bottom).toList();
        final bottomIndex = bottom.indexWhere((n) => n.key == current);

        return Scaffold(
          backgroundColor: YouthTheme.background,
          drawer: narrow
              ? Drawer(
                  child: _SidebarContent(
                    role: role,
                    current: current,
                    compact: false,
                  ),
                )
              : null,
          floatingActionButton: narrow && onPrimary != null
              ? FloatingActionButton.extended(
                  onPressed: onPrimary,
                  backgroundColor: YouthTheme.purple,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  icon: Icon(primaryIcon),
                  label: Text(
                    primaryLabel ?? 'New',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                )
              : null,
          bottomNavigationBar: narrow && bottomIndex >= 0
              ? Container(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: YouthTheme.border)),
                  ),
                  child: NavigationBar(
                    selectedIndex: bottomIndex,
                    onDestinationSelected: (i) =>
                        _openNav(context, bottom[i], current),
                    destinations: [
                      for (final n in bottom)
                        NavigationDestination(icon: Icon(n.icon), label: n.label),
                    ],
                  ),
                )
              : null,
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!narrow)
                SizedBox(
                  width: full ? 272 : 88,
                  child: _SidebarContent(
                    role: role,
                    current: current,
                    compact: !full,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(
                      title: title,
                      subtitle: subtitle,
                      role: role,
                      wide: !narrow,
                      primaryLabel: primaryLabel,
                      primaryIcon: primaryIcon,
                      onPrimary: onPrimary,
                    ),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sidebar
// ─────────────────────────────────────────────────────────────────────────────

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.role,
    required this.current,
    required this.compact,
  });

  final UserRole role;
  final NavKey current;
  final bool compact;

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 20, 14, 8),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.6,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final navs = _navFor(role);
    final acts = _actionsFor(role);
    final user = auth.current;
    final name = user?.name ?? 'Guest';

    final header = InkWell(
      onTap: () => goTo(context, homeFor(role)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(compact ? 0 : 22, 24, compact ? 0 : 22, 14),
        child: compact
            ? const Center(child: BrandMark(size: 44))
            : Row(
                children: [
                  const BrandMark(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Youth Program',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _portalLabel(role),
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );

    final footer = Container(
      margin: EdgeInsets.fromLTRB(compact ? 12 : 14, 8, compact ? 12 : 14, 16),
      padding: EdgeInsets.all(compact ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: '$name · ${role.label}',
                  child: Avatar(name, size: 40, gradient: YouthTheme.blueGradient),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: () => signOut(context),
                  icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 20),
                ),
              ],
            )
          : Row(
              children: [
                Avatar(name, size: 40, gradient: YouthTheme.blueGradient),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        role.label,
                        style: const TextStyle(color: Colors.white54, fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: () => signOut(context),
                  icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 20),
                ),
              ],
            ),
    );

    return Container(
      decoration: const BoxDecoration(gradient: YouthTheme.sidebarGradient),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            children: [
              header,
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
                  children: [
                    if (!compact) _label('MENU') else const SizedBox(height: 10),
                    for (final n in navs)
                      _NavTile(
                        icon: n.icon,
                        label: n.label,
                        active: n.key == current,
                        compact: compact,
                        badge: n.badge?.call() ?? 0,
                        onTap: () => _openNav(context, n, current),
                      ),
                    if (acts.isNotEmpty) ...[
                      if (!compact)
                        _label('QUICK ACTIONS')
                      else
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Colors.white12),
                        ),
                      for (final a in acts)
                        _NavTile(
                          icon: a.icon,
                          label: a.label,
                          active: false,
                          compact: compact,
                          onTap: () async {
                            await a.run(context);
                            dataTick.value++;
                          },
                        ),
                    ],
                  ],
                ),
              ),
              footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.compact,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final iconColor = active ? const Color(0xFFC9C2FF) : Colors.white70;

    final content = compact
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: iconColor, size: 23),
                  if (badge > 0)
                    Positioned(
                      right: -3,
                      top: -3,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: YouthTheme.coral,
                          shape: BoxShape.circle,
                          border: Border.all(color: YouthTheme.sidebarTop, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
        : Stack(
            children: [
              if (active)
                Positioned(
                  left: 0,
                  top: 12,
                  bottom: 12,
                  child: Container(
                    width: 3.5,
                    decoration: const BoxDecoration(
                      color: YouthTheme.sidebarAccent,
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(icon, color: iconColor, size: 21),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: active ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (badge > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: YouthTheme.coral,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );

    final tile = Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: active ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          hoverColor: Colors.white.withValues(alpha: 0.06),
          splashColor: Colors.white.withValues(alpha: 0.08),
          onTap: onTap,
          child: content,
        ),
      ),
    );

    return compact ? Tooltip(message: label, preferBelow: false, child: tile) : tile;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top bar
// ─────────────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.subtitle,
    required this.role,
    required this.wide,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
  });

  final String title;
  final String? subtitle;
  final UserRole role;
  final bool wide;
  final String? primaryLabel;
  final IconData primaryIcon;
  final VoidCallback? onPrimary;

  Widget _squareButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: YouthTheme.background,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, size: 20, color: YouthTheme.navy),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final screenW = MediaQuery.sizeOf(context).width;

    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: YouthTheme.border)),
      ),
      child: Row(
        children: [
          if (!wide && !canPop)
            _squareButton(
              icon: Icons.menu_rounded,
              tooltip: 'Menu',
              onTap: () => Scaffold.of(context).openDrawer(),
            ),
          if (canPop)
            _squareButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onTap: () => Navigator.of(context).maybePop(),
            ),
          if (canPop && wide)
            _squareButton(
              icon: Icons.home_rounded,
              tooltip: 'Home',
              onTap: () => goTo(context, homeFor(role)),
            ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: YouthTheme.navy,
                    fontSize: wide ? 21 : 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: YouthTheme.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (screenW >= 1250)
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: YouthTheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.today_rounded, size: 16, color: YouthTheme.purple),
                  const SizedBox(width: 7),
                  Text(
                    fmtLongDate(kToday),
                    style: const TextStyle(
                      color: YouthTheme.navy,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          if (wide && onPrimary != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: onPrimary,
                icon: Icon(primaryIcon, size: 19),
                label: Text(primaryLabel ?? 'New'),
              ),
            ),
          OnlineToggle(compact: !wide),
          const SizedBox(width: 8),
          _Bell(role: role),
          const SizedBox(width: 8),
          _UserMenu(role: role, showName: screenW >= 1000),
        ],
      ),
    );
  }
}

class _Note {
  const _Note(this.icon, this.color, this.title, this.body);

  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

List<_Note> _notesFor(UserRole role) {
  final out = <_Note>[];

  switch (role) {
    case UserRole.family:
      if (auth.children.isEmpty) return out;
      final s = db.myChild;
      if (s.missingForms.isNotEmpty) {
        out.add(_Note(
          Icons.description_rounded,
          YouthTheme.orange,
          '${s.missingForms.length} form(s) need attention',
          s.missingForms.join(', '),
        ));
      }
      final next = db.events
          .where((e) => e.enrolled.contains(s.id) && !e.date.isBefore(kToday))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      if (next.isNotEmpty) {
        out.add(_Note(
          Icons.event_available_rounded,
          YouthTheme.green,
          'Next up: ${next.first.name}',
          '${fmtDate(next.first.date)} · ${next.first.time}',
        ));
      }
    case UserRole.staff:
      final n = todaysAlertKids().length;
      if (n > 0) {
        out.add(_Note(
          Icons.warning_amber_rounded,
          YouthTheme.coral,
          '$n student(s) with medical alerts today',
          'Review the Safety alerts page before check-in.',
        ));
      }
      for (final m in db.messages.take(3)) {
        out.add(_Note(Icons.mail_rounded, YouthTheme.blue, 'Message from ${m.from}', m.text));
      }
    case UserRole.director:
      final missing = db.students.where((s) => s.missingForms.isNotEmpty).length;
      if (missing > 0) {
        out.add(_Note(
          Icons.description_rounded,
          YouthTheme.orange,
          '$missing student(s) missing forms',
          'Follow up with families from the Overview page.',
        ));
      }
      for (final m in db.messages.take(3)) {
        out.add(_Note(Icons.mail_rounded, YouthTheme.blue, 'Message from ${m.from}', m.text));
      }
  }

  return out;
}

class _Bell extends StatelessWidget {
  const _Bell({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final notes = _notesFor(role);

    return PopupMenuButton<int>(
      tooltip: 'Notifications',
      offset: const Offset(0, 54),
      constraints: const BoxConstraints(minWidth: 340, maxWidth: 360),
      itemBuilder: (ctx) => [
        PopupMenuItem<int>(
          enabled: false,
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Notifications',
                  style: TextStyle(
                    color: YouthTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              if (notes.isNotEmpty) Pill('${notes.length} new', color: YouthTheme.purple),
            ],
          ),
        ),
        if (notes.isEmpty)
          const PopupMenuItem<int>(
            enabled: false,
            padding: EdgeInsets.fromLTRB(18, 4, 18, 14),
            child: Text(
              "You're all caught up!",
              style: TextStyle(color: YouthTheme.muted, fontSize: 13),
            ),
          ),
        for (final n in notes)
          PopupMenuItem<int>(
            enabled: false,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(n.icon, color: n.color, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: const TextStyle(
                          color: YouthTheme.navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: YouthTheme.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: YouthTheme.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none_rounded, size: 22, color: YouthTheme.navy),
            if (notes.isNotEmpty)
              Positioned(
                right: 1,
                top: 0,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: YouthTheme.coral,
                    shape: BoxShape.circle,
                    border: Border.all(color: YouthTheme.background, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UserMenu extends StatelessWidget {
  const _UserMenu({required this.role, required this.showName});

  final UserRole role;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final name = auth.current?.name ?? 'Guest';
    final email = auth.current?.email ?? '';

    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 54),
      onSelected: (v) {
        if (v == 'home') goTo(context, homeFor(role));
        if (v == 'out') signOut(context);
      },
      itemBuilder: (ctx) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Row(
            children: [
              Avatar(name, size: 40),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: YouthTheme.navy,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      email.isEmpty ? role.label : '${role.label} · $email',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: YouthTheme.muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'home',
          child: Row(
            children: [
              Icon(Icons.home_rounded, size: 19, color: YouthTheme.navy),
              SizedBox(width: 12),
              Text('Home', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'out',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 19, color: Color(0xFFD94B4B)),
              SizedBox(width: 12),
              Text(
                'Sign out',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD94B4B),
                ),
              ),
            ],
          ),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Avatar(name, size: 40),
          if (showName) ...[
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: YouthTheme.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  role.label,
                  style: const TextStyle(color: YouthTheme.muted, fontSize: 11.5),
                ),
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, color: YouthTheme.muted, size: 20),
          ],
        ],
      ),
    );
  }
}