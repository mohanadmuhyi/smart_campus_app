import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'models/class_item.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Hive.initFlutter();
  Hive.registerAdapter(ClassItemAdapter());

  final prefs = await SharedPreferences.getInstance();

  runApp(CampusApp(prefs: prefs));
}

class CampusApp extends StatefulWidget {
  final SharedPreferences prefs;

  const CampusApp({super.key, required this.prefs});

  @override
  State<CampusApp> createState() => _CampusAppState();
}

class _CampusAppState extends State<CampusApp> {
  bool registering = false;

  final authStream = FirebaseAuth.instance.authStateChanges();

  late bool dark = widget.prefs.getBool('darkMode') ?? false;

  Future<void> changeTheme(bool value) async {
    setState(() => dark = value);
    await widget.prefs.setBool('darkMode', value);
  }

  ThemeData theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF285A91),
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF4F7FB)
          : colors.surface,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.symmetric(vertical: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Campus',
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: StreamBuilder<User?>(
        stream: authStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final user = snapshot.data;

          if (user == null || registering) {
            return AuthScreen(
              onRegistering: (value) {
                if (registering != value) {
                  setState(() => registering = value);
                }
              },
            );
          }

          return CampusShell(
            key: ValueKey(user.uid),
            user: user,
            dark: dark,
            onTheme: changeTheme,
          );
        },
      ),
    );
  }
}

class CampusShell extends StatefulWidget {
  final User user;
  final bool dark;
  final ValueChanged<bool> onTheme;

  const CampusShell({
    super.key,
    required this.user,
    required this.dark,
    required this.onTheme,
  });

  @override
  State<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<CampusShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(user: widget.user),
      ScheduleScreen(uid: widget.user.uid),
      const WeatherScreen(),
      ProfileScreen(
        user: widget.user,
        dark: widget.dark,
        onTheme: widget.onTheme,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text([
          'Smart Campus',
          'My schedule',
          'Campus info',
          'My profile',
        ][index]),
      ),
      body: SafeArea(
        child: pages[index],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_outlined),
            label: 'Campus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}