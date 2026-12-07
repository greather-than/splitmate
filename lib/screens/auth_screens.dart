import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'admin_screens.dart';
import 'user_screens.dart';

void logout(BuildContext context) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int _role = 0; // 0 = User, 1 = Admin
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      showSnack(context, 'Enter your email and password');
      return;
    }
    // TODO: replace with real authentication (AuthService) and a role check.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _role == 0 ? const UserShell() : const AdminShell(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Body(
          children: [
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text('S',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700)),
              ),
            ),
            const Text('SplitMate',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
            Muted(_role == 0
                ? 'Log in to split bills with your roommates.'
                : 'Admin access: manage users and groups.'),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('User')),
                ButtonSegment(value: 1, label: Text('Admin')),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: Colors.white,
              ),
            ),
            AppField(
              label: 'Email',
              hint: 'Enter your email',
              controller: _email,
              keyboard: TextInputType.emailAddress,
            ),
            AppField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _password,
              obscure: true,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: LinkButton('Forgot password?',
                  () => openPage(context, const ForgotScreen())),
            ),
            PrimaryButton(
                'Log in as ${_role == 0 ? 'User' : 'Admin'}', _login),
            if (_role == 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Muted('New here?'),
                  LinkButton('Create an account',
                      () => openPage(context, const RegisterScreen())),
                ],
              )
            else
              const Center(
                  child: Muted('Admin accounts are created by the system owner.')),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _register() {
    if (_name.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _password.text.isEmpty) {
      showSnack(context, 'Please fill in all fields');
      return;
    }
    if (_password.text != _confirm.text) {
      showSnack(context, 'Passwords do not match');
      return;
    }
    // TODO: save the new user with AuthService (hashed password).
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const UserShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const BackRow(),
        const PageTitle('Create account'),
        AppField(label: 'Full name', hint: 'Enter your name', controller: _name),
        AppField(
            label: 'Email',
            hint: 'Enter your email',
            controller: _email,
            keyboard: TextInputType.emailAddress),
        AppField(
            label: 'Password',
            hint: 'Create a password',
            controller: _password,
            obscure: true),
        AppField(
            label: 'Confirm password',
            hint: 'Re-enter password',
            controller: _confirm,
            obscure: true),
        const Spacer(),
        PrimaryButton('Create account', _register),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Muted('Already have an account?'),
            LinkButton('Log in', () => Navigator.pop(context)),
          ],
        ),
      ],
    );
  }
}

class ForgotScreen extends StatefulWidget {
  const ForgotScreen({super.key});

  @override
  State<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends State<ForgotScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (_email.text.trim().isEmpty) {
      showSnack(context, 'Enter your email');
      return;
    }
    showSnack(context, 'Reset link sent (demo)');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Body(
      children: [
        const BackRow(),
        const PageTitle('Reset password'),
        const Muted('Enter your email and we will send a reset link.'),
        AppField(
            label: 'Email',
            hint: 'Enter your email',
            controller: _email,
            keyboard: TextInputType.emailAddress),
        const Spacer(),
        PrimaryButton('Send reset link', _send),
      ],
    );
  }
}
