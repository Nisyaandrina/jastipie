import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ============================================================================
// AUTHENTICATION & SPLASH
// ============================================================================
import 'pages/splash_screen.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';

// ============================================================================
// HOME PAGES
// ============================================================================
import 'pages/home/main_home.dart';
import 'pages/home/home_page.dart';
import 'pages/home/create_trip_page.dart';
import 'pages/home/create_request_page.dart';
import 'pages/home/matching_trip_page.dart';
import 'pages/home/matching_request_page.dart';
import 'pages/home/detail_trip_page.dart';
import 'pages/home/detail_request_page.dart';
import 'pages/home/activity_page.dart';
import 'pages/home/profile_page.dart';

// ============================================================================
// BOOKING PAGES
// ============================================================================
import 'pages/booking/booking_list_page.dart';
import 'pages/booking/my_booking_page.dart';
import 'pages/booking/incoming_booking_page.dart';

// ============================================================================
// MESSAGE PAGES (Under Development)
// ============================================================================
import 'pages/message/message_list_page.dart';
import 'pages/message/chat_page.dart';
import 'pages/message/group_chat_page.dart';

// ============================================================================
// REVIEW PAGES (Under Development)
// ============================================================================
import 'pages/review/review_page.dart';

/// ============================================================================
/// GLOBAL KEYS - Untuk navigasi dan snackbar tanpa BuildContext
/// ============================================================================
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// ============================================================================
/// MAIN FUNCTION - Entry Point Aplikasi
/// ============================================================================
void main() async {
  // Pastikan Flutter binding sudah initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientasi ke portrait mode saja
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Jalankan aplikasi
  runApp(const JastipieApp());
}

/// ============================================================================
/// JASTIPIE APP - Root Widget
/// ============================================================================
class JastipieApp extends StatelessWidget {
  const JastipieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ========================================================================
      // APP CONFIGURATION
      // ========================================================================
      navigatorKey: navKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Jastipie - Jasa Titip Online',

      // ========================================================================
      // THEME CONFIGURATION
      // ========================================================================
      theme: ThemeData(
        // Primary Color
        primarySwatch: Colors.blue,
        primaryColor: const Color(0xFF2196F3),
        
        // Background
        scaffoldBackgroundColor: Colors.white,
        
        // Use Material 3
        useMaterial3: true,

        // AppBar Theme
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Button Themes
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 2,
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF2196F3),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF2196F3),
            side: const BorderSide(color: Color(0xFF2196F3)),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        // Card Theme
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        ),

        // Input Decoration Theme
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color(0xFF2196F3),
              width: 2,
            ),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),

        // Floating Action Button Theme
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
        ),

        // Bottom Navigation Bar Theme
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: Color(0xFF2196F3),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.bold,
          ),
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
        ),

        // Progress Indicator Theme
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFF2196F3),
        ),

        // Divider Theme
        dividerTheme: DividerThemeData(
          color: Colors.grey[300],
          thickness: 1,
        ),
      ),

      // ========================================================================
      // INITIAL ROUTE - Splash Screen sebagai halaman pertama
      // ========================================================================
      initialRoute: '/splash',

      // ========================================================================
      // ROUTE GENERATOR - Menangani semua navigasi
      // ========================================================================
      onGenerateRoute: (settings) {
        print('🔀 Navigating to: ${settings.name}');

        switch (settings.name) {
          // ====================================================================
          // SPLASH & AUTH ROUTES
          // ====================================================================
          case '/splash':
            return MaterialPageRoute(
              builder: (_) => const SplashScreen(),
            );

          case '/login':
            return MaterialPageRoute(
              builder: (_) => const LoginPage(),
            );

          case '/register':
            return MaterialPageRoute(
              builder: (_) => const RegisterPage(),
            );

          // ====================================================================
          // MAIN HOME ROUTES
          // ====================================================================
          case '/mainHome':
            return MaterialPageRoute(
              builder: (_) => const MainHomePage(),
            );

          case '/home':
            return MaterialPageRoute(
              builder: (_) => const HomePage(),
            );

          case '/activity':
            return MaterialPageRoute(
              builder: (_) => const ActivityPage(),
            );

          case '/profile':
            return MaterialPageRoute(
              builder: (_) => const ProfilePage(),
            );

          // ====================================================================
          // TRIP & REQUEST ROUTES
          // ====================================================================
          case '/addTrip':
            return MaterialPageRoute(
              builder: (_) => const CreateTripPage(),
            );

          case '/addRequest':
            return MaterialPageRoute(
              builder: (_) => const CreateRequestPage(),
            );

          case '/matchTrip':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => MatchingTripPage(
                requestId: args['requestId'],
                category: args['category'],
              ),
            );

          case '/matchRequest':
            return MaterialPageRoute(
              builder: (_) => const MatchingRequestPage(),
            );

          case '/tripDetail':
            final id = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => DetailTripPage(tripId: id),
            );

          case '/requestDetail':
            final id = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => DetailRequestPage(requestId: id),
            );

          // ====================================================================
          // BOOKING ROUTES
          // ====================================================================
          case '/bookingList':
            final id = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => BookingListPage(jastiperId: id),
            );

          case '/myBooking':
            return MaterialPageRoute(
              builder: (_) => const MyBookingPage(),
            );

          case '/incomingBooking':
            return MaterialPageRoute(
              builder: (_) => const IncomingBookingPage(),
            );

          // ====================================================================
          // MESSAGE ROUTES (Under Development)
          // ====================================================================
          case '/messageList':
            return MaterialPageRoute(
              builder: (_) => const MessageListPage(),
            );

          case '/chat':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ChatPage(
                receiverId: args['receiverId'],
                receiverName: args['receiverName'],
              ),
            );

          case '/groupChat':
            final tripId = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => GroupChatPage(tripId: tripId),
            );

          // ====================================================================
          // REVIEW ROUTES (Under Development)
          // ====================================================================
          case '/review':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ReviewPage(
                bookingId: args['bookingId'],
                reviewedId: args['reviewedId'],
                reviewedName: args['reviewedName'],
              ),
            );

          // ====================================================================
          // 404 - ROUTE NOT FOUND
          // ====================================================================
          default:
            print('❌ Route not found: ${settings.name}');
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: const Text('Error'),
                ),
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Halaman tidak ditemukan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Route: ${settings.name}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {
                          navKey.currentState?.pushReplacementNamed('/home');
                        },
                        child: const Text('Kembali ke Home'),
                      ),
                    ],
                  ),
                ),
              ),
            );
        }
      },
    );
  }
}