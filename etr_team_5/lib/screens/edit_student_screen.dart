import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../mock_data.dart';
import '../shell.dart';
import '../widgets.dart';

Future<String?> _askPerson(BuildContext context, {required bool needPhone}) {
  final name = TextEditingController();
  final phone = TextEditingController();
  String? nameErr, phoneErr;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
        title: Row(
          children: [
            IconTile(
              needPhone ? Icons.contact_phone_rounded : Icons.verified_user_rounded,
              color: needPhone ? YouthTheme.blue : YouthTheme.green,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(needPhone ? 'Add emergency contact' : 'Add approved pickup'),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              TextField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Name',
                  prefixIcon: const Icon(Icons.person_rounded, size: 20),
                  errorText: nameErr,
                ),
              ),
              if (needPhone) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone (10 digits)',
                    prefixIcon: const Icon(Icons.phone_rounded, size: 20),
                    errorText: phoneErr,
                  ),
                ),
              ],
            ],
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
            onPressed: () {
              final digits = phone.text.replaceAll(RegExp(r'\D'), '');
              setD(() {
                nameErr = name.text.trim().isEmpty ? 'Enter a name' : null;
                phoneErr = needPhone && digits.length != 10 ? 'Not a real phone number' : null;
              });
              if (nameErr == null && phoneErr == null) {
                Navigator.pop(ctx, needPhone ? '${name.text.trim()} – $digits' : name.text.trim());
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    ),
  );
}

class EditStudentScreen extends StatefulWidget {
  const EditStudentScreen({super.key});

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  final _s = db.myChild;
  late final _name = TextEditingController(text: _s.name);
  late final _dob = TextEditingController(text: _s.dob);
  late final _allergies = TextEditingController(text: _s.allergies.join(', '));
  late final List<String> _contacts = [..._s.emergencyContacts];
  late final List<String> _pickup = [..._s.approvedPickup];
  late final Map<String, bool> _forms = {..._s.forms};
  String? _nameErr;

  @override
  void dispose() {
    _name.dispose();
    _dob.dispose();
    _allergies.dispose();
    super.dispose();
  }

  List<String> get _newAllergies =>
      _allergies.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _save() async {
    setState(() => _nameErr = _name.text.trim().isEmpty ? 'Name is required' : null);
    if (_nameErr != null) return;

    final changes = <String>[];
    var risky = false;
    if (_name.text.trim() != _s.name) changes.add('Name: ${_s.name} → ${_name.text.trim()}');
    if (_dob.text.trim() != _s.dob) changes.add('Date of birth updated');
    if (_newAllergies.join(', ') != _s.allergies.join(', ')) {
      changes.add('Allergies: ${_newAllergies.isEmpty ? "none" : _newAllergies.join(", ")}');
      risky = true;
    }
    if (_contacts.join('|') != _s.emergencyContacts.join('|')) changes.add('Emergency contacts updated');
    if (_pickup.join('|') != _s.approvedPickup.join('|')) {
      changes.add('Approved pickup: ${_pickup.join(", ")}');
      risky = true;
    }
    _forms.forEach((k, v) {
      if (_s.forms[k] != v) changes.add('$k: ${v ? "signed" : "missing"}');
    });

    if (changes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No changes to save')));
      return;
    }
    if (!requireOnline(context)) return; // draft stays on screen

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
        title: const Row(
          children: [
            IconTile(Icons.fact_check_rounded, color: YouthTheme.purple, size: 42),
            SizedBox(width: 12),
            Expanded(child: Text('Review your changes')),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                for (final c in changes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Icon(Icons.circle, size: 7, color: YouthTheme.purple),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(c, style: const TextStyle(height: 1.35))),
                      ],
                    ),
                  ),
                if (risky) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFD4D4)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Color(0xFFD94B4B), size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Risky change: this affects who can pick up your child or medical alerts. Please confirm it is correct.',
                            style: TextStyle(
                              color: Color(0xFFB8323D),
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 46)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm and save'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    _s.name = _name.text.trim();
    _s.dob = _dob.text.trim();
    _s.allergies = _newAllergies;
    _s.emergencyContacts = [..._contacts];
    _s.approvedPickup = [..._pickup];
    _s.forms = {..._forms};
    db.log('Parent', 'updated ${_s.name}: ${changes.join("; ")}');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
    closeOrHome(context);
  }

  Widget _card(IconData icon, Color color, String title, Widget child, {Widget? trailing}) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(icon, color: color, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: YouthTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget _listSection(
    String title,
    IconData icon,
    Color color,
    List<String> items,
    bool needPhone,
  ) {
    return _card(
      icon,
      color,
      title,
      trailing: TextButton.icon(
        icon: const Icon(Icons.add_rounded, size: 19),
        label: const Text('Add'),
        onPressed: () async {
          final v = await _askPerson(context, needPhone: needPhone);
          if (v != null) setState(() => items.add(v));
        },
      ),
      items.isEmpty
          ? const Text(
              'Nothing added yet.',
              style: TextStyle(color: YouthTheme.muted, fontSize: 13),
            )
          : Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.only(left: 14, right: 4),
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
                            items[i],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              color: YouthTheme.text,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove',
                          icon: const Icon(Icons.delete_outline_rounded, size: 20),
                          color: const Color(0xFFD94B4B),
                          onPressed: () => setState(() => items.removeAt(i)),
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
    return AppShell(
      title: 'Student information',
      subtitle: 'Keep ${_s.name}\'s profile up to date',
      current: NavKey.profile,
      child: PageList(
        maxWidth: 820,
        children: [
          const OfflineBanner(),
          _card(
            Icons.person_rounded,
            YouthTheme.purple,
            'Basic information',
            Column(
              children: [
                TextField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: 'Student name',
                    prefixIcon: const Icon(Icons.face_rounded, size: 20),
                    errorText: _nameErr,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _dob,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth (YYYY-MM-DD)',
                    prefixIcon: Icon(Icons.cake_rounded, size: 20),
                  ),
                ),
              ],
            ),
          ),
          _card(
            Icons.medical_services_rounded,
            YouthTheme.coral,
            'Allergies / medical alerts',
            TextField(
              controller: _allergies,
              decoration: const InputDecoration(
                hintText: 'Separate with commas',
                prefixIcon: Icon(Icons.warning_amber_rounded, size: 20),
              ),
            ),
          ),
          _listSection('Emergency contacts', Icons.phone_rounded, YouthTheme.blue, _contacts, true),
          _listSection('Approved pickup list', Icons.verified_user_rounded, YouthTheme.green, _pickup, false),
          _card(
            Icons.description_rounded,
            YouthTheme.orange,
            'Consent forms',
            Column(
              children: [
                for (final k in _forms.keys)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: YouthTheme.background,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: CheckboxListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      controlAffinity: ListTileControlAffinity.trailing,
                      title: Text(
                        k,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      subtitle: Text(
                        _forms[k]! ? 'Signed' : 'Missing',
                        style: TextStyle(
                          color: _forms[k]! ? YouthTheme.green : const Color(0xFFD94B4B),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      value: _forms[k],
                      onChanged: (v) => setState(() => _forms[k] = v ?? false),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => closeOrHome(context),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: const Text('Save changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}