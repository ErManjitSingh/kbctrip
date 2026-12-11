import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final data = await guestLogin(email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      await AuthScope.read(context).signIn(data.accessToken, data.guest);
      if (!mounted) return;
      context.go('/account');
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Sign in failed', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const PageTitle('Welcome back'),
          const PageSubtitle('Sign in to manage holds and trips.'),
          const SizedBox(height: 24),
          LabeledField(label: 'Email', controller: _email, keyboardType: TextInputType.emailAddress),
          LabeledField(label: 'Password', controller: _password, obscureText: true, onSubmitted: (_) => _submit()),
          PrimaryButton(label: _busy ? 'Signing in…' : 'Sign in', onPressed: _busy ? null : _submit),
          const SizedBox(height: 20),
          Text.rich(
            TextSpan(
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
              children: [
                const TextSpan(text: 'New here? '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: GestureDetector(
                    onTap: () => context.push('/signup'),
                    child: const Text(
                      'Join KBC Trip',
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
