import 'package:flutter/material.dart';
import '../../services/session_manager.dart';
import '../../models/user.dart';
import '../../main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? currentUser;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  /// Load data user dari session
  Future<void> loadUserData() async {
    setState(() => loading = true);

    try {
      // ✅ Ambil user dari session
      final user = await SessionManager.instance.getCurrentUser();

      if (user == null) {
        // Redirect ke login jika session expired
        navKey.currentState?.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        currentUser = user;
        loading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  /// Logout user
  Future<void> logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // Show loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );

              // ✅ Hapus session
              await SessionManager.instance.clearSession();

              if (!mounted) return;

              // Hide loading
              Navigator.pop(context);

              // Redirect ke login
              navKey.currentState?.pushNamedAndRemoveUntil(
                '/login',
                (route) => false,
              );

              // Show snackbar
              messengerKey.currentState?.showSnackBar(
                const SnackBar(
                  content: Text('Berhasil logout'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text(
              'Keluar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil Saya"),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ================================================================
            // HEADER PROFILE
            // ================================================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF2196F3),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: Color(0xFF2196F3),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Name
                  Text(
                    currentUser?.name ?? 'User',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Email
                  Text(
                    currentUser?.email ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Role Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Text(
                      currentUser?.role == 'JASTIPER' ? 'Jastiper' : 'Penitip',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ================================================================
            // MENU LIST
            // ================================================================
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildMenuItem(
                    icon: Icons.person_outline,
                    title: 'Informasi Akun',
                    subtitle: 'Lihat dan edit profil Anda',
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => _buildAccountInfoDialog(),
                      );
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.bookmark_border,
                    title: 'Booking Saya',
                    subtitle: 'Lihat semua booking Anda',
                    onTap: () {
                      navKey.currentState?.pushNamed('/myBooking');
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.history,
                    title: 'Riwayat Transaksi',
                    subtitle: 'Lihat riwayat aktivitas',
                    onTap: () {
                      // Pindah ke tab activity
                      messengerKey.currentState?.showSnackBar(
                        const SnackBar(
                          content: Text('Lihat di tab Aktivitas'),
                        ),
                      );
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.star_border,
                    title: 'Rating & Ulasan',
                    subtitle: 'Lihat rating Anda',
                    onTap: () {
                      messengerKey.currentState?.showSnackBar(
                        const SnackBar(
                          content: Text('Fitur dalam pengembangan'),
                        ),
                      );
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Pengaturan',
                    subtitle: 'Kelola preferensi aplikasi',
                    onTap: () {
                      messengerKey.currentState?.showSnackBar(
                        const SnackBar(
                          content: Text('Fitur dalam pengembangan'),
                        ),
                      );
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.help_outline,
                    title: 'Bantuan & Dukungan',
                    subtitle: 'FAQ dan hubungi kami',
                    onTap: () {
                      messengerKey.currentState?.showSnackBar(
                        const SnackBar(
                          content: Text('Fitur dalam pengembangan'),
                        ),
                      );
                    },
                  ),

                  _buildMenuItem(
                    icon: Icons.info_outline,
                    title: 'Tentang Aplikasi',
                    subtitle: 'Versi 1.0.0',
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'JASTIPIE',
                        applicationVersion: '1.0.0',
                        applicationIcon: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2196F3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.shopping_bag,
                            size: 35,
                            color: Colors.white,
                          ),
                        ),
                        children: const [
                          Text(
                            'Aplikasi Jasa Titip Online yang menghubungkan '
                            'Jastiper dan Penitip dengan mudah, aman, dan terpercaya.',
                            style: TextStyle(height: 1.5),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Dikembangkan oleh:\nKelompok 3 - SI UNSIKA',
                            style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // ============================================================
                  // LOGOUT BUTTON
                  // ============================================================
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.exit_to_app, color: Colors.red),
                      label: const Text(
                        'Keluar',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: logout,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build menu item
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF2196F3).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF2196F3),
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  /// Build account info dialog
  Widget _buildAccountInfoDialog() {
    return AlertDialog(
      title: const Text('Informasi Akun'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Nama', currentUser?.name ?? '-'),
            _buildInfoRow('Email', currentUser?.email ?? '-'),
            _buildInfoRow('Telepon', currentUser?.phone ?? '-'),
            _buildInfoRow('Peran', currentUser?.role ?? '-'),
            _buildInfoRow('User ID', currentUser?.id?.toString() ?? '-'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }

  /// Build info row
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}