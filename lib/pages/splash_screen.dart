import 'package:flutter/material.dart';
import '../main.dart';
import '../services/session_manager.dart';

/// Splash Screen - Halaman pertama saat app dibuka
/// 
/// Fungsi:
/// 1. Menampilkan logo dan nama aplikasi
/// 2. Cek status login user
/// 3. Auto redirect ke home jika sudah login, atau ke login page jika belum
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    // Setup animation untuk fade in effect
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );
    
    // Start animation
    _animationController.forward();
    
    // Cek login status setelah 2 detik
    _checkLoginStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Cek apakah user sudah login atau belum
  /// Jika sudah login → ke MainHomePage
  /// Jika belum login → ke LoginPage
  Future<void> _checkLoginStatus() async {
    // Tunggu 2 detik untuk tampilkan splash screen
    await Future.delayed(const Duration(seconds: 2));

    // Cek login status dari SessionManager
    final isLoggedIn = await SessionManager.instance.isLoggedIn();

    // Pastikan widget masih mounted sebelum navigate
    if (!mounted) return;

    if (isLoggedIn) {
      // User sudah login, langsung ke home
      print('✅ User already logged in, redirecting to home...');
      
      // Optional: ambil data user untuk log
      final user = await SessionManager.instance.getCurrentUser();
      if (user != null) {
        print('👤 Welcome back, ${user.name}!');
      }
      
      navKey.currentState?.pushReplacementNamed('/mainHome');
    } else {
      // User belum login, ke login page
      print('❌ No active session, redirecting to login...');
      navKey.currentState?.pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2196F3), // Biru primary
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo App
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_bag,
                    size: 70,
                    color: Color(0xFF2196F3),
                  ),
                ),

                const SizedBox(height: 30),

                // App Name
                const Text(
                  'JASTIPIE',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 3,
                  ),
                ),

                const SizedBox(height: 8),

                // Tagline
                const Text(
                  'Jasa Titip Online',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 50),

                // Loading Indicator
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3,
                  ),
                ),

                const SizedBox(height: 20),

                // Loading Text
                const Text(
                  'Memuat...',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}