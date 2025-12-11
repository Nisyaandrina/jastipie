import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// HOME
import 'pages/home/home_page.dart';
import 'pages/home/create_trip_page.dart';
import 'pages/home/create_request_page.dart';
import 'pages/home/matching_trip_page.dart';
import 'pages/home/matching_request_page.dart';
import 'pages/home/detail_trip_page.dart';
import 'pages/home/detail_request_page.dart';

// BOOKING
import 'pages/booking/booking_list_page.dart';
import 'pages/booking/my_booking_page.dart';

/// GLOBAL KEYS (AMAN UNTUK NAVIGASI TANPA ASYNC)
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const JastipieApp());
}

class JastipieApp extends StatelessWidget {
  const JastipieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Jastipie',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),

      initialRoute: '/home',

      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/home':
            return MaterialPageRoute(builder: (_) => const HomePage());

          case '/addTrip':
            return MaterialPageRoute(builder: (_) => const CreateTripPage());

          case '/addRequest':
            return MaterialPageRoute(builder: (_) => const CreateRequestPage());

          case '/matchTrip':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => MatchingTripPage(
                requestId: args['requestId'],
                category: args['category'],
              ),
            );

          case '/matchRequest':
            return MaterialPageRoute(builder: (_) => const MatchingRequestPage());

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

          case '/bookingList':
            final id = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => BookingListPage(jastiperId: id),
            );

          // ⭐ YANG KURANG (TAMBAHAN)
          case '/myBooking':
            return MaterialPageRoute(
              builder: (_) => const MyBookingPage(),
            );

          default:
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Route tidak ditemukan')),
              ),
            );
        }
      },
    );
  }
}
