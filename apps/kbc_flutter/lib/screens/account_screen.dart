import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/site_footer.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _filledFor;
  var _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final guest = AuthScope.of(context).guest;
    final key = guest?.id ?? '';
    if (_filledFor == key) return;
    _filledFor = key;
    _name.text = guest?.name ?? '';
    _phone.text = guest?.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final auth = AuthScope.read(context);
    final token = auth.token;
    if (token == null) return;
    setState(() => _busy = true);
    try {
      final updated = await updateGuestMe(token, name: _name.text.trim(), phone: _phone.text.trim());
      auth.updateGuest(updated);
      if (!mounted) return;
      await showMessage(context, 'Saved', 'Profile updated.');
    } on ApiException catch (error) {
      if (!mounted) return;
      await showMessage(context, 'Could not save', error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    if (!auth.ready) return const SafeArea(child: LoadingBlock());
    final guest = auth.guest;
    if (auth.token == null || guest == null) {
      return SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const BrandMark(),
            const SizedBox(height: 24),
            const PageTitle('Your trip account'),
            const PageSubtitle('One login for holds, tickets, and cancellations.'),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Sign in', onPressed: () => context.push('/login')),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Create account',
              variant: ButtonVariant.secondary,
              onPressed: () => context.push('/signup'),
            ),
            const SiteFooter(),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          const BrandMark(),
          const SizedBox(height: 24),
          PageTitle(guest.name),
          PageSubtitle(guest.email),
          const SizedBox(height: 24),
          LabeledField(label: 'Name', controller: _name, textCapitalization: TextCapitalization.words),
          LabeledField(label: 'Phone', controller: _phone, keyboardType: TextInputType.phone),
          PrimaryButton(label: _busy ? 'Saving…' : 'Save profile', onPressed: _busy ? null : _save),
          const SizedBox(height: 10),
          PrimaryButton(label: 'My trips', variant: ButtonVariant.secondary, onPressed: () => context.go('/trips')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Cab quotes', variant: ButtonVariant.secondary, onPressed: () => context.push('/cabs/quotes')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Trains', variant: ButtonVariant.secondary, onPressed: () => context.push('/trains')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Cabs', variant: ButtonVariant.secondary, onPressed: () => context.push('/cabs')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Offers', variant: ButtonVariant.secondary, onPressed: () => context.push('/offers')),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Sign out', variant: ButtonVariant.ghost, onPressed: () => auth.signOut()),
          const SizedBox(height: 32),
          const Text(
            'Marketplace guest account. Hotel ops stay in admin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SiteFooter(),
        ],
      ),
    );
  }
}
