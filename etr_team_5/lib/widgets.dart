import 'package:flutter/material.dart';
import 'mock_data.dart';
import 'models.dart';
import 'app_theme.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

String fmtLongDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';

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

// ─────────────────────────────────────────────────────────────────────────────
// Connection status
// ─────────────────────────────────────────────────────────────────────────────

/// Simulated internet connection toggle, shown as a status pill.
class OnlineToggle extends StatelessWidget {
  const OnlineToggle({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: db.online,
      builder: (context, on, _) {
        final c = on ? YouthTheme.green : YouthTheme.coral;
        return Tooltip(
          message: on ? 'Online - tap to go offline' : 'Offline - tap to reconnect',
          child: Material(
            color: c.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => db.online.value = !on,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 13,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      on ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                      size: 18,
                      color: c,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: 7),
                      Text(
                        on ? 'Online' : 'Offline',
                        style: TextStyle(
                          color: c,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0E5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFD5B2)),
          ),
          child: const Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: Color(0xFFD97724)),
              SizedBox(width: 11),
              Expanded(
                child: Text(
                  'You are offline. Showing saved data. Reconnect to submit changes.',
                  style: TextStyle(
                    color: Color(0xFF995016),
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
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

// ─────────────────────────────────────────────────────────────────────────────
// Building blocks
// ─────────────────────────────────────────────────────────────────────────────

/// White rounded surface with a soft shadow. The base of every card.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(vertical: 6),
    this.onTap,
    this.color = Colors.white,
    this.gradient,
    this.borderColor,
    this.shadow = true,
    this.radius = 20,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final Gradient? gradient;
  final Color? borderColor;
  final bool shadow;
  final double radius;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(padding: padding, child: child);

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          hoverColor: YouthTheme.purple.withValues(alpha: 0.03),
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? YouthTheme.border),
        boxShadow: shadow ? YouthTheme.softShadow : null,
      ),
      child: content,
    );
  }
}

/// Small colored status pill.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.color, this.icon});

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Initial-letter avatar.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 44, this.gradient});

  final String name;
  final double size;
  final Gradient? gradient;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: gradient ?? YouthTheme.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Tinted rounded square holding an icon.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, required this.color, this.size = 46});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}

/// The logo mark used in the sidebar and sign-in screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8F82FF), Color(0xFF3985F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: YouthTheme.glow(YouthTheme.purple),
      ),
      child: Icon(Icons.diversity_3_rounded, color: Colors.white, size: size * 0.55),
    );
  }
}

/// Section heading with an optional trailing widget.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [YouthTheme.purple, YouthTheme.blue],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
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
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Gradient hero banner with soft decorative circles.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.gradient = YouthTheme.primaryGradient,
    this.footer,
    this.icon,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final Widget? footer;
  final IconData? icon;

  Widget _orb(double d, double alpha) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: YouthTheme.glow(YouthTheme.purple).map((s) => BoxShadow(
              color: s.color.withValues(alpha: 0.18),
              blurRadius: s.blurRadius,
              offset: s.offset,
            )).toList(),
      ),
      child: Stack(
        children: [
          Positioned(right: -50, top: -60, child: _orb(220, 0.08)),
          Positioned(right: 70, bottom: -80, child: _orb(170, 0.06)),
          Positioned(left: -40, bottom: -90, child: _orb(150, 0.05)),
          Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white70, size: 16),
                      const SizedBox(width: 7),
                    ],
                    Text(
                      eyebrow.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                if (footer != null) ...[
                  const SizedBox(height: 22),
                  footer!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Translucent stat shown inside a HeroBanner footer.
class HeroStat extends StatelessWidget {
  const HeroStat({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Metric card with an icon, big number and label.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Panel(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, color: color, size: 42),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              height: 1,
              fontWeight: FontWeight.w800,
              color: YouthTheme.navy,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: YouthTheme.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(
              caption!,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lays out children in an even row (used for stat cards).
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.children, this.gap = 14});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

/// Friendly empty state.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.color = YouthTheme.teal,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            IconTile(icon, color: color, size: 58),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
                color: YouthTheme.navy,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: YouthTheme.muted, fontSize: 12.5),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Label + value + progress bar.
class ProgressRow extends StatelessWidget {
  const ProgressRow({
    super.key,
    required this.label,
    required this.valueText,
    required this.progress,
    this.color = YouthTheme.purple,
    this.caption,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: YouthTheme.navy,
              ),
            ),
            Text(
              valueText,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0).toDouble(),
            minHeight: 9,
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 7),
          Text(
            caption!,
            style: const TextStyle(color: YouthTheme.muted, fontSize: 11.5),
          ),
        ],
      ],
    );
  }
}

/// Calendar-style date chip.
class DateBadge extends StatelessWidget {
  const DateBadge(this.date, {super.key, this.color = YouthTheme.purple});

  final DateTime date;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _months[date.month - 1].toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            '${date.day}',
            style: TextStyle(
              color: color,
              fontSize: 22,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Two columns on wide screens, stacked on narrow ones.
class TwoCol extends StatelessWidget {
  const TwoCol({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 3,
    this.rightFlex = 2,
    this.breakpoint = 900,
    this.gap = 22,
  });

  final Widget left;
  final Widget right;
  final int leftFlex;
  final int rightFlex;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: leftFlex, child: left),
              SizedBox(width: gap),
              Expanded(flex: rightFlex, child: right),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [left, right],
        );
      },
    );
  }
}

/// Responsive grid of equal-width cards.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.children,
    this.minWidth = 420,
    this.spacing = 16,
    this.runSpacing = 4,
  });

  final List<Widget> children;
  final double minWidth;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        var cols = ((box.maxWidth + spacing) / (minWidth + spacing)).floor();
        if (cols < 1) cols = 1;
        final w = (box.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final c in children) SizedBox(width: w, child: c),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Domain widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Color-coded alert badge.
class AlertBadge extends StatelessWidget {
  const AlertBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9E8),
        borderRadius: BorderRadius.circular(999),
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

/// Student profile card.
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
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Avatar(student.name, size: 50),
          const SizedBox(width: 14),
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
                      fontSize: 12.5,
                    ),
                  ),
                ],
                if (student.allergies.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final a in student.allergies) AlertBadge(a),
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
    );
  }
}

/// A single family/staff message.
class MessageTile extends StatelessWidget {
  const MessageTile(this.message, {super.key});

  final Message message;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Avatar(
            message.from,
            size: 42,
            gradient: YouthTheme.blueGradient,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        message.from,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: YouthTheme.navy,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Text(
                      fmtDate(message.sent),
                      style: const TextStyle(
                        color: YouthTheme.muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  message.text,
                  style: const TextStyle(
                    color: YouthTheme.text,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Red-tinted medical alert row.
class AlertStudentTile extends StatelessWidget {
  const AlertStudentTile({super.key, required this.student, this.onTap});

  final Student student;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Panel(
      onTap: onTap,
      color: const Color(0xFFFFF4F4),
      borderColor: const Color(0xFFFFD9D9),
      shadow: false,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const IconTile(Icons.warning_amber_rounded, color: Color(0xFFD94B4B), size: 44),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: const TextStyle(
                    color: Color(0xFF9E3030),
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Allergy: ${student.allergies.join(", ")}',
                  style: const TextStyle(color: Color(0xFFB54A4A), fontSize: 12.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFFD94B4B)),
        ],
      ),
    );
  }
}

/// Student form completion card.
class FormProgressBanner extends StatelessWidget {
  const FormProgressBanner({super.key, required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {
    final total = student.forms.length;
    final missing = student.missingForms;
    final completed = total - missing.length;
    final progress = total == 0 ? 1.0 : completed / total;

    if (missing.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: YouthTheme.tealGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: YouthTheme.glow(YouthTheme.teal)
              .map((s) => BoxShadow(
                    color: s.color.withValues(alpha: 0.15),
                    blurRadius: s.blurRadius,
                    offset: s.offset,
                  ))
              .toList(),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 32),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All forms completed!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Your registration is up to date.',
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(Icons.description_rounded, color: YouthTheme.orange, size: 42),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Registration progress',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: YouthTheme.navy,
                  ),
                ),
              ),
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: YouthTheme.purple,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFEDEAF7),
              valueColor: const AlwaysStoppedAnimation(YouthTheme.purple),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${missing.length} form(s) still need attention:',
            style: const TextStyle(
              color: YouthTheme.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final form in missing)
                Pill(form, color: const Color(0xFFD94B4B), icon: Icons.edit_note_rounded),
            ],
          ),
        ],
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
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
      title: const Row(
        children: [
          IconTile(Icons.mark_email_unread_rounded, color: YouthTheme.purple, size: 42),
          SizedBox(width: 12),
          Text('New message'),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: TextField(
          controller: c,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Write your message here...',
            alignLabelWithHint: true,
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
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
  Widget heading(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: YouthTheme.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget row(IconData icon, Color color, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: YouthTheme.background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: YouthTheme.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    constraints: const BoxConstraints(maxWidth: 580),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        14,
        22,
        MediaQuery.of(ctx).viewInsets.bottom + 22,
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
            const SizedBox(height: 22),
            Row(
              children: [
                Avatar(s.name, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        style: Theme.of(ctx).textTheme.headlineMedium,
                      ),
                      if (viewer == UserRole.director) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Date of birth: ${s.dob}',
                          style: const TextStyle(
                            color: YouthTheme.muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            heading('Medical alerts', Icons.medical_services_rounded, YouthTheme.coral),
            if (s.allergies.isEmpty)
              row(Icons.check_circle_rounded, YouthTheme.green, 'No allergy alerts')
            else
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final a in s.allergies) AlertBadge('Allergy: $a'),
                ],
              ),
            heading('Emergency contacts', Icons.phone_rounded, YouthTheme.blue),
            if (s.emergencyContacts.isEmpty)
              row(Icons.info_outline_rounded, YouthTheme.muted, 'None added yet'),
            for (final c in s.emergencyContacts)
              row(Icons.phone_outlined, YouthTheme.blue, c),
            heading('Approved pickup', Icons.verified_user_rounded, YouthTheme.green),
            if (s.approvedPickup.isEmpty)
              row(Icons.info_outline_rounded, YouthTheme.muted, 'None added yet'),
            for (final p in s.approvedPickup)
              row(Icons.verified_user_outlined, YouthTheme.green, p),
            heading('Forms', Icons.description_rounded, YouthTheme.orange),
            if (s.missingForms.isEmpty)
              row(Icons.check_circle_rounded, YouthTheme.green, 'All forms completed')
            else
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final f in s.missingForms)
                    Pill('Missing: $f', color: const Color(0xFFD94B4B)),
                ],
              ),
            if (viewer == UserRole.director) ...[
              heading('Director note', Icons.sticky_note_2_rounded, YouthTheme.purple),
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
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Pickup / sign out'),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onPickup();
                  },
                ),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Sign-in layout (role select, login, create account, forgot password)
// ─────────────────────────────────────────────────────────────────────────────

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.maxFormWidth = 440,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final double maxFormWidth;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YouthTheme.background,
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 900;
          final canBack = Navigator.of(context).canPop();

          final form = SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 40 : 20,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxFormWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (canBack)
                            Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => Navigator.of(context).maybePop(),
                                child: Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: YouthTheme.border),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 20,
                                    color: YouthTheme.navy,
                                  ),
                                ),
                              ),
                            ),
                          const Spacer(),
                          const OnlineToggle(),
                        ],
                      ),
                      SizedBox(height: wide ? 30 : 18),
                      if (!wide) ...[
                        const Row(
                          children: [
                            BrandMark(size: 40),
                            SizedBox(width: 12),
                            Text(
                              'Youth Program',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: YouthTheme.navy,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                      ],
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: YouthTheme.muted,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const OfflineBanner(),
                      child,
                      if (footer != null) ...[
                        const SizedBox(height: 22),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );

          if (!wide) return form;

          return Row(
            children: [
              const Expanded(flex: 5, child: _BrandPanel()),
              Expanded(flex: 4, child: form),
            ],
          );
        },
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  Widget _orb(double d, double alpha) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  Widget _feature(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF111C4E), Color(0xFF3B2F9E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(right: -90, top: -90, child: _orb(340, 0.06)),
          Positioned(left: -70, bottom: 120, child: _orb(240, 0.05)),
          Positioned(right: 80, bottom: -120, child: _orb(300, 0.05)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      BrandMark(size: 46),
                      SizedBox(width: 14),
                      Text(
                        'Youth Program',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'Everything your\nyouth program needs,\nin one place.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Safe check-in, secure family information and simple\nscheduling for parents, staff and directors.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _feature(
                    Icons.shield_rounded,
                    'Role-based security',
                    'Each person only sees what they need to see.',
                  ),
                  _feature(
                    Icons.fact_check_rounded,
                    'Attendance & safe pickup',
                    'Check-ins, approved pickup lists and instant undo.',
                  ),
                  _feature(
                    Icons.description_rounded,
                    'Forms & consent tracking',
                    'Know exactly which forms are still missing.',
                  ),
                  const Spacer(),
                  const Text(
                    'Prototype - use made-up names and data only.',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}