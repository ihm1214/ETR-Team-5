import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../auth.dart';
import '../shell.dart';
import '../widgets.dart';
import 'family_home_screen.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _child = TextEditingController();
  final _dob = TextEditingController();
  String? _nameErr, _emailErr, _passErr, _pass2Err, _childErr;
  bool _hide = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    _child.dispose();
    _dob.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _nameErr = _name.text.trim().isEmpty ? 'Enter your name' : null;
      _emailErr = isValidEmail(_email.text) ? null : 'Enter a valid email address';
      _passErr = passwordProblem(_pass.text);
      _pass2Err = _pass.text == _pass2.text ? null : 'Passwords do not match';
      _childErr = _child.text.trim().isEmpty ? "Enter your child's name" : null;
    });
    if ([_nameErr, _emailErr, _passErr, _pass2Err, _childErr].any((e) => e != null)) return;
    if (!requireOnline(context)) return;

    final err = auth.signUpParent(
      name: _name.text,
      email: _email.text,
      password: _pass.text,
      childName: _child.text,
      childDob: _dob.text,
    );
    if (err != null) {
      setState(() => _emailErr = err);
      return;
    }
    // New account: the child's profile starts blank (no allergies, contacts, or forms).
    goTo(context, const FamilyHomeScreen());
  }

  Widget _heading(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            IconTile(icon, color: YouthTheme.purple, size: 34),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                color: YouthTheme.navy,
                fontWeight: FontWeight.w800,
                fontSize: 15.5,
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    Widget gap() => const SizedBox(height: 14);

    return AuthScaffold(
      title: 'Create your account',
      subtitle: 'Set up your parent account and your child\'s profile.',
      maxFormWidth: 520,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Panel(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(Icons.person_rounded, 'Parent / guardian'),
                TextField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Your name',
                    prefixIcon: const Icon(Icons.badge_rounded, size: 20),
                    errorText: _nameErr,
                  ),
                ),
                gap(),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: const Icon(Icons.mail_rounded, size: 20),
                    errorText: _emailErr,
                  ),
                ),
                gap(),
                TextField(
                  controller: _pass,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    helperText: 'At least 8 characters, with a letter and a number',
                    prefixIcon: const Icon(Icons.lock_rounded, size: 20),
                    errorText: _passErr,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _hide ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _hide = !_hide),
                    ),
                  ),
                ),
                gap(),
                TextField(
                  controller: _pass2,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                    errorText: _pass2Err,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _heading(Icons.child_care_rounded, 'Your child'),
                TextField(
                  controller: _child,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: "Child's name",
                    prefixIcon: const Icon(Icons.face_rounded, size: 20),
                    errorText: _childErr,
                  ),
                ),
                gap(),
                TextField(
                  controller: _dob,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth (YYYY-MM-DD, optional)',
                    prefixIcon: Icon(Icons.cake_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Allergies, emergency contacts, pickup list, and forms can be added after you sign in.',
                  style: TextStyle(color: YouthTheme.muted, fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _submit, child: const Text('Create account')),
          const SizedBox(height: 14),
          const Text(
            'Prototype: use made-up names and data only.',
            textAlign: TextAlign.center,
            style: TextStyle(color: YouthTheme.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}