import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty || _password.text.length < 6) {
      await showMessage(context, 'Check details', 'Name, email, and a password of 6 or more characters are required.');
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await guestRegister(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        phone: _phone.text.trim(),
      );
      if (!mounted) return;
      await AuthScope.read(context).signIn(data.accessToken, data.guest);
      if (!mounted) return;
      context.go('/account');
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Could not join', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join KBC Trip')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const PageTitle('Join KBC Trip'),
          const PageSubtitle('One account for stays across India.'),
          const SizedBox(height: 24),
          LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          LabeledField(label: 'Password', controller: _password, obscureText: true),
          PrimaryButton(label: _busy ? 'Creating…' : 'Create account', onPressed: _busy ? null : _submit),
          const SizedBox(height: 20),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
              children: [
                const TextSpan(text: 'Already have an account? '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: GestureDetector(
                    onTap: () => context.push('/login'),
                    child: const Text(
                      'Sign in',
                      style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
