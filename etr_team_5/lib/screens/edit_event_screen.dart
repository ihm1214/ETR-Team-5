import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';

class EditEventScreen extends StatefulWidget {
  const EditEventScreen({super.key, this.event});
  final ProgramEvent? event; // null = create new

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  late final _name = TextEditingController(text: widget.event?.name ?? '');
  late final _time = TextEditingController(text: widget.event?.time ?? '');
  late final _location = TextEditingController(text: widget.event?.location ?? '');
  late final _desc = TextEditingController(text: widget.event?.description ?? '');
  late final _cap = TextEditingController(text: '${widget.event?.capacity ?? 15}');
  late final _forms = TextEditingController(text: widget.event?.requiredForms.join(', ') ?? '');
  late final _staff = TextEditingController(text: widget.event?.staff.join(', ') ?? '');
  late DateTime _date = widget.event?.date ?? kToday;
  late DateTime _deadline = widget.event?.deadline ?? kToday;
  String? _nameErr, _capErr;

  @override
  void dispose() {
    _name.dispose();
    _time.dispose();
    _location.dispose();
    _desc.dispose();
    _cap.dispose();
    _forms.dispose();
    _staff.dispose();
    super.dispose();
  }

  List<String> _split(String t) =>
      t.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2026),
        lastDate: DateTime(2028),
      );

  void _save() {
    final cap = int.tryParse(_cap.text.trim());
    setState(() {
      _nameErr = _name.text.trim().isEmpty ? 'Enter an event name' : null;
      _capErr = (cap == null || cap < 1) ? 'Enter a number above 0' : null;
    });
    if (_nameErr != null || _capErr != null) return;
    if (!requireOnline(context)) return;

    final e = widget.event ??
        ProgramEvent(
          id: 'E-${db.events.length + 1}',
          name: '',
          date: _date,
          time: '',
          location: '',
          description: '',
          deadline: _deadline,
          capacity: 1,
          requiredForms: [],
          staff: [],
        );
    e
      ..name = _name.text.trim()
      ..date = _date
      ..time = _time.text.trim()
      ..location = _location.text.trim()
      ..description = _desc.text.trim()
      ..deadline = _deadline
      ..capacity = cap!
      ..requiredForms = _split(_forms.text)
      ..staff = _split(_staff.text);
    if (widget.event == null) db.events.add(e);
    db.log('Staff/Director', '${widget.event == null ? "created" : "edited"} event ${e.name}');
    closeOrHome(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
        title: const Row(
          children: [
            IconTile(Icons.delete_outline_rounded, color: YouthTheme.coral, size: 42),
            SizedBox(width: 12),
            Expanded(child: Text('Delete this event?')),
          ],
        ),
        content: const Text('Families signed up will lose this event.'),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: YouthTheme.coral,
              minimumSize: const Size(0, 46),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    db.events.remove(widget.event);
    db.log('Staff/Director', 'deleted event ${widget.event!.name}');
    closeOrHome(context);
  }

  Widget _dateField(String label, DateTime value, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_rounded, size: 19),
          suffixIcon: const Icon(Icons.expand_more_rounded),
        ),
        child: Text(
          fmtLongDate(value),
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: YouthTheme.text,
          ),
        ),
      ),
    );
  }

  Widget _card(IconData icon, Color color, String title, List<Widget> children) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(icon, color: color, size: 38),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  color: YouthTheme.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.event != null;
    Widget gap() => const SizedBox(height: 14);

    return AppShell(
      title: editing ? 'Edit event' : 'Create event',
      subtitle: editing ? widget.event!.name : 'Add a new program to the calendar',
      current: editing ? NavKey.programs : NavKey.create,
      child: PageList(
        maxWidth: 780,
        children: [
          const OfflineBanner(),
          _card(Icons.edit_note_rounded, YouthTheme.purple, 'Basics', [
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'Event name',
                prefixIcon: const Icon(Icons.title_rounded, size: 20),
                errorText: _nameErr,
              ),
            ),
            gap(),
            TextField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Program description',
                alignLabelWithHint: true,
              ),
            ),
          ]),
          _card(Icons.schedule_rounded, YouthTheme.blue, 'When & where', [
            _dateField('Date', _date, () async {
              final d = await _pick(_date);
              if (d != null) setState(() => _date = d);
            }),
            gap(),
            TextField(
              controller: _time,
              decoration: const InputDecoration(
                labelText: 'Time',
                prefixIcon: Icon(Icons.access_time_rounded, size: 20),
              ),
            ),
            gap(),
            TextField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.location_on_rounded, size: 20),
              ),
            ),
            gap(),
            _dateField('Sign-up deadline', _deadline, () async {
              final d = await _pick(_deadline);
              if (d != null) setState(() => _deadline = d);
            }),
          ]),
          _card(Icons.groups_rounded, YouthTheme.teal, 'Capacity & requirements', [
            TextField(
              controller: _cap,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Capacity',
                prefixIcon: const Icon(Icons.people_alt_rounded, size: 20),
                errorText: _capErr,
              ),
            ),
            gap(),
            TextField(
              controller: _forms,
              decoration: const InputDecoration(
                labelText: 'Required forms (comma separated)',
                prefixIcon: Icon(Icons.description_rounded, size: 20),
              ),
            ),
            gap(),
            TextField(
              controller: _staff,
              decoration: const InputDecoration(
                labelText: 'Staff list (comma separated)',
                prefixIcon: Icon(Icons.badge_rounded, size: 20),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => closeOrHome(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text(editing ? 'Save changes' : 'Create event'),
                ),
              ),
            ],
          ),
          if (editing)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: const Color(0xFFD94B4B)),
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                label: const Text('Delete event'),
              ),
            ),
        ],
      ),
    );
  }
}