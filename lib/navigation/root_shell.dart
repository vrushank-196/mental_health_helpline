import 'package:material_ui/material_ui.dart';

import '../screens/help/help_now_screen.dart';
import '../screens/help/help_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/learn/learn_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/tools/tools_screen.dart';
import '../services/external_links.dart';
import '../services/location_service.dart';
import '../services/math_stats_store.dart';
import '../services/trusted_contacts_store.dart';

/// The main frame of the app: five tabs along the bottom and one screen
/// for the selected tab.
class RootShell extends StatefulWidget {
  const RootShell({
    super.key,
    required this.contactsStore,
    required this.mathStatsStore,
    this.locationService = const GeolocatorLocationService(),
    this.openExternally = launchExternally,
  });

  /// Trusted contacts saved on this phone. Shared by Help (SOS) and Settings.
  final TrustedContactsStore contactsStore;

  /// Private mental-math stats saved on this phone.
  final MathStatsStore mathStatsStore;

  /// Finds the current location for SOS. Tests pass a fake.
  final LocationService locationService;

  /// Opens dialer and SMS links. Tests pass a fake.
  final ExternalOpener openExternally;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  /// Which tab is open. 0 = Home, 1 = Help, 2 = Tools, 3 = Learn, 4 = Settings.
  int _selectedIndex = 0;

  /// Changes the open tab. Also passed to HomeScreen so its shortcut cards
  /// can jump straight to another tab.
  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Opens the calm "I need help now" screen on top of the current tab.
  Future<void> _openHelpNow() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => HelpNowScreen(
          contactsStore: widget.contactsStore,
          locationService: widget.locationService,
          openExternally: widget.openExternally,
          onOpenSettings: () {
            Navigator.of(context).pop();
            _selectTab(4);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = <Widget>[
      HomeScreen(onOpenTab: _selectTab, onOpenHelpNow: _openHelpNow),
      HelpScreen(
        contactsStore: widget.contactsStore,
        locationService: widget.locationService,
        openExternally: widget.openExternally,
        onOpenSettings: () => _selectTab(4),
        onOpenHelpNow: _openHelpNow,
      ),
      ToolsScreen(mathStatsStore: widget.mathStatsStore),
      const LearnScreen(),
      SettingsScreen(contactsStore: widget.contactsStore),
    ];

    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs never loses
      // what the user was doing (for example, a running exercise timer).
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent),
            label: 'Help',
          ),
          NavigationDestination(
            icon: Icon(Icons.self_improvement_outlined),
            selectedIcon: Icon(Icons.self_improvement),
            label: 'Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
