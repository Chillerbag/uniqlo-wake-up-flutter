import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uniqlo_wake_up/app_provider.dart';
import 'package:uniqlo_wake_up/pages/alarm_page.dart';
import 'package:uniqlo_wake_up/pages/first_startup_page.dart';
import 'package:uniqlo_wake_up/pages/home_page.dart';
import 'package:uniqlo_wake_up/pages/settings_page.dart';
import 'package:uniqlo_wake_up/pages/world_page.dart';
import 'package:uniqlo_wake_up/utils/style.dart';

// todo save the city/country to device for offline usage!
// as well as last weather! (and day)
// TODO: make sure we have a stop alarm button on home page!
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // need this since we use storage before runApp.
  await Alarm.init();
  AppProvider appProvider = AppProvider();
  // TODO loading screen instead of this...
  await appProvider.init();
  runApp(
    ChangeNotifierProvider.value(value: appProvider, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    ThemeData todaysStyle = Style().themeData;

    return MaterialApp(
      title: 'Uniqlo Wake Up',
      theme: todaysStyle,
      home: const AppWrapper(),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  int _selectedIndex = 0;
  final List<Widget> _pages = [
    HomePage(),
    AlarmPage(),
    WorldPage(),
    SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();

    if (appProvider.needsLocationPrompt) {
      return Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        body: Center(child: FirstStartupPage()),
      );
    } else {
      return Scaffold(
        backgroundColor: Theme.of(context).primaryColor,
        body: Center(child: _pages.elementAt(_selectedIndex)),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          backgroundColor: Theme.of(context).primaryColor,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.schedule, color: Colors.white, size: 64),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.alarm, color: Colors.white, size: 64),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.language, color: Colors.white, size: 64),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings, color: Colors.white, size: 64),
              label: '',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.grey,
          onTap: _onItemTapped,
        ),
      );
    }
  }
}
