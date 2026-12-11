import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';

const _tokenKey = 'kbc_trip_token';

class GuestAuth extends ChangeNotifier {
  bool ready = false;
  GuestProfile? guest;
  String? token;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_tokenKey);
      if (stored == null || stored.isEmpty) {
        ready = true;
        notifyListeners();
        return;
      }
      final profile = await getGuestMe(stored);
      if (profile != null) {
        token = stored;
        guest = profile;
      } else {
        await prefs.remove(_tokenKey);
      }
    } catch (_) {
      token = null;
      guest = null;
    }
    ready = true;
    notifyListeners();
  }

  Future<void> signIn(String nextToken, GuestProfile nextGuest) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, nextToken);
    token = nextToken;
    guest = nextGuest;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    token = null;
    guest = null;
    notifyListeners();
  }

  void updateGuest(GuestProfile next) {
    guest = next;
    notifyListeners();
  }
}

class AuthScope extends InheritedNotifier<GuestAuth> {
  const AuthScope({super.key, required GuestAuth auth, required super.child}) : super(notifier: auth);

  static GuestAuth of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope is missing above this widget');
    return scope!.notifier!;
  }

  static GuestAuth read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AuthScope>();
    assert(element != null, 'AuthScope is missing above this widget');
    return (element!.widget as AuthScope).notifier!;
  }
}
