import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'pages/splash_screen.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home/main_home.dart';
import 'pages/home/create_trip_page.dart';
import 'pages/home/create_request_page.dart';
import 'pages/home/detail_trip_page.dart';
import 'pages/home/detail_request_page.dart';

// ✅ Global Keys untuk Navigation dan SnackBar
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize database dengan handling yang lebih baik
    final db = await DatabaseService.instance.database;
    
    // Cek apakah tabel session ada
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='session'"
    );
    
    if (tables.isEmpty) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS session(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          role TEXT NOT NULL,
          phone TEXT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP
        );
      ''');
    }
    
  } catch (e) {
    // Jangan crash app, tetap lanjutkan
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jastip App',
      navigatorKey: navKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/mainHome': (context) => const MainHome(),
        '/addTrip': (context) => const CreateTripPage(),
        '/addRequest': (context) => const CreateRequestPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/tripDetail') {
          final tripId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => DetailTripPage(tripId: tripId),
          );
        }
        if (settings.name == '/requestDetail') {
          final requestId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => DetailRequestPage(requestId: requestId),
          );
        }
        return null;
      },
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Route tidak ditemukan: ${settings.name}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: const Text('Ke Login'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}