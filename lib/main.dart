import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/trusted_contacts_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load trusted contacts saved on this phone before the app starts.
  // No network, no login, nothing leaves the device.
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final TrustedContactsStore contactsStore = TrustedContactsStore(prefs)
    ..load();

  runApp(MentalHealthApp(contactsStore: contactsStore));
}
