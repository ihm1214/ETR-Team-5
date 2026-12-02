import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../auth.dart';
import '../models.dart';
import '../shell.dart';
import '../widgets.dart';
import 'create_account_screen.dart';
import 'director_home_screen.dart';
import 'family_home_screen.dart';
import 'forgot_password_screen.dart';
import 'staff_home_screen.dart';

Widget homeFor(UserRole r) => switch (r) {
      UserRole.family => const FamilyHomeScreen(),
      UserRole.staff => const StaffHomeScreen(),
      UserRole.director => const DirectorHomeScreen(),
    };

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.role});
  final UserRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _emailErr, _passErr, _loginErr;
  bool _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  (String, String) get _demo => switch (widget.role) {
        UserRole.family => ('parent@demo.org', 'Parent1234!'),
        UserRole.staff => ('staff@demo.org', 'Staff1234!'),
        UserRole.director => ('director@demo.org', 'Director1234!'),
      };

  void _login() {
    setState(() {
      _loginErr = null;
      _emailErr = isValidEmail(_email.text) ? null : 'Enter a valid email address';
      _passErr = _pass.text.isEmpty ? 'Enter your password' : null;
    });
    if (_emailErr != null || _passErr != null) return;
    if (!requireOnline(context)) return;

    final err = auth.logIn(widget.role, _email.text, _pass.text);
    if (err != null) {
      setState(() => _loginErr = err);
      return;
    }
    goTo(context, homeFor(widget.role));
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final demo = _demo;

    return AuthScaffold(
      title: '${role.label} sign in',
      subtitle: 'Enter your email and password to continue.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Username / email',
              prefixIcon: const Icon(Icons.mail_rounded, size: 20),
              errorText: _emailErr,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _pass,
            obscureText: _hide,
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: 'Password',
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
          if (_loginErr != null)
            Container(
              margin: const EdgeInsets.only(top: 14),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFD4D4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Color(0xFFD94B4B), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _loginErr!,
                      style: const TextStyle(
                        color: Color(0xFF9E3030),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
              ),
              child: const Text('Forgot password? Use a one-time code'),
            ),
          ),
          const SizedBox(height: 6),
          FilledButton(onPressed: _login, child: const Text('Log in')),
          if (role == UserRole.family) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CreateAccountScreen()),
              ),
              label: const Text('Create account'),
            ),
          ],
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F1FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: YouthTheme.purple.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                const IconTile(Icons.bolt_rounded, color: YouthTheme.purple, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo account',
                        style: TextStyle(
                          color: YouthTheme.navy,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${demo.$1} / ${demo.$2}',
                        style: const TextStyle(color: YouthTheme.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _email.text = demo.$1;
                    _pass.text = demo.$2;
                    _emailErr = null;
                    _passErr = null;
                    _loginErr = null;
                  }),
                  child: const Text('Autofill'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}