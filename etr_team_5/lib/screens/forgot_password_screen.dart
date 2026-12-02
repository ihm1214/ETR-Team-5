import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPass = TextEditingController();
  int _step = 0; // 0 email, 1 code + new password, 2 done
  String? _err;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPass.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      setState(() => _err = 'Enter a valid email address');
      return;
    }
    setState(() {
      _err = null;
      _step = 1;
      _info = 'Code sent (prototype code: 123456). It expires in 10 minutes.';
    });
  }

  void _reset() {
    if (_code.text.trim() != '123456') {
      setState(() => _err = 'Incorrect or expired code');
    } else if (_newPass.text.length < 8) {
      setState(() => _err = 'Password must be at least 8 characters');
    } else {
      setState(() {
        _err = null;
        _step = 2;
      });
    }
  }

  Widget _steps() => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= _step ? YouthTheme.purple : const Color(0xFFE2E5F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final subtitle = switch (_step) {
      0 => 'Enter your email and we will send you a one-time code.',
      1 => 'Enter the code we sent you and choose a new password.',
      _ => 'All done!',
    };

    return AuthScaffold(
      title: 'Forgot your password?',
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _steps(),
          if (_step == 0) ...[
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              onSubmitted: (_) => _sendCode(),
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.mail_rounded, size: 20),
                errorText: _err,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _sendCode, child: const Text('Send code')),
          ],
          if (_step == 1) ...[
            if (_info != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8F3),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFC6EBDD)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mark_email_read_rounded, color: YouthTheme.green, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _info!,
                        style: const TextStyle(
                          color: Color(0xFF16705A),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            TextField(
              controller: _code,
              decoration: InputDecoration(
                labelText: 'One-time code',
                prefixIcon: const Icon(Icons.vpn_key_rounded, size: 20),
                errorText: _err,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New password',
                prefixIcon: Icon(Icons.lock_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _reset, child: const Text('Set new password')),
            TextButton(
              onPressed: () => setState(
                () => _info = 'New code sent (prototype code: 123456).',
              ),
              child: const Text('Resend code'),
            ),
          ],
          if (_step == 2)
            Panel(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: const Column(
                children: [
                  IconTile(Icons.check_circle_rounded, color: YouthTheme.green, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'Password updated',
                    style: TextStyle(
                      color: YouthTheme.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'You can log in now.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: YouthTheme.muted),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to login'),
          ),
        ],
      ),
    );
  }
}