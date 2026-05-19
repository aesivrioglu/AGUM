import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'theme/transitions.dart';
import 'pages/login.dart';
import 'pages/signup.dart';
import 'pages/homescreen.dart';
import 'pages/settingspage.dart';
import 'providers/reservation_provider.dart';
import 'providers/events_provider.dart';
import 'providers/campus_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ChangeNotifierProvider(create: (_) => EventsProvider()),
        ChangeNotifierProvider(create: (_) => CampusProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (_, theme, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AGUM',
        theme: theme.themeData,
        darkTheme: AppTheme.dark(),
        themeMode: theme.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        initialRoute: '/login',
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/login':
              return AppRoute.fade(const LoginScreen());
            case '/signup':
              return AppRoute.slide(const SignUpScreen());
            case '/home':
              return AppRoute.fade(const HomeScreen());
            case '/settings':
              return AppRoute.slide(const SettingsPage());
            default:
              return null;
          }
        },
      ),
    );
  }
}

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  ThemeData get themeData =>
      _isDarkMode ? AppTheme.dark() : AppTheme.light();
}
