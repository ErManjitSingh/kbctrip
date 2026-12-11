import 'package:material_ui/material_ui.dart';

import 'auth.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KbcApp());
}

class KbcApp extends StatefulWidget {
  const KbcApp({super.key});

  @override
  State<KbcApp> createState() => _KbcAppState();
}

class _KbcAppState extends State<KbcApp> {
  final _auth = GuestAuth();
  late final _router = buildRouter();

  @override
  void initState() {
    super.initState();
    _auth.restore();
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      auth: _auth,
      child: MaterialApp.router(
        title: 'KBC Trip',
        theme: buildTheme(),
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
