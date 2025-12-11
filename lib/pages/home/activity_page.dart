import 'package:flutter/material.dart';
import '../../services/session_manager.dart';
import '../../services/booking_service.dart';
import '../../services/trip_service.dart';
import '../../services/request_service.dart';
import '../../main.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final bookingService = BookingService();
  final tripService = TripService();
  final requestService = RequestService();

  List<Map<String, dynamic>> myBookings = [];
  List<Map<String, dynamic>> myTrips = [];
  List<Map<String, dynamic>> myRequests = [];

  bool loading = true;
  String userRole = '';
  int? userId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    setState(() => loading = true);

    try {
      // ✅ Ambil user ID dan role dari session
      userId = await SessionManager.instance.getUserId();
      final role = await SessionManager.instance.getUserRole();

      if (userId == null) {
        // Redirect ke login jika session expired
        navKey.currentState?.pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
        return;
      }

      userRole = role ?? '';

      if (role == 'JASTIPER') {
        // Load data untuk Jastiper
        final bookings = await bookingService.getBookingsForJastiper(userId!);
        final trips = await tripService.getAllTrips();

        if (!mounted) return;

        setState(() {
          myBookings = bookings;
          myTrips = trips.where((t) => t['jastiper_id'] == userId).toList();
          loading = false;
        });
      } else {
        // Load data untuk Penitip
        final bookings = await bookingService.getBookingsForPenitip(userId!);
        final requests = await requestService.getAllRequests();

        if (!mounted) return;

        setState(() {
          myBookings = bookings;
          myRequests =
              requests.where((r) => r['penitip_id'] == userId).toList();
          loading = false;
        });
      }
    } catch (e) {
      print('Error loading activity data: $e');
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aktivitas Saya"),
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: "Booking"),
            Tab(text: "Trip/Request"),
            Tab(text: "Riwayat"),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildBookingTab(),
                _buildTripRequestTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  // =========================================================================
  // TAB 1: BOOKING
  // =========================================================================
  Widget _buildBookingTab() {
    final activeBookings = myBookings
        .where((b) =>
            b['status'] == 'PENDING' ||
            b['status'] == 'CONFIRMED' ||
            b['status'] == 'ACCEPTED')
        .toList();

    if (activeBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.bookmark_border,
        message: 'Belum ada booking aktif',
        description: userRole == 'JASTIPER'
            ? 'Booking dari Penitip akan muncul di sini'
            : 'Buat request dan book trip untuk memulai',
      );
    }

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: activeBookings.length,
        itemBuilder: (context, index) {
          final booking = activeBookings[index];
          return _buildBookingCard(booking);
        },
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    Color statusColor = Colors.orange;
    IconData statusIcon = Icons.pending_actions;

    switch (booking['status']) {
      case 'CONFIRMED':
      case 'ACCEPTED':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'COMPLETED':
        statusColor = Colors.blue;
        statusIcon = Icons.done_all;
        break;
      case 'CANCELED':
      case 'REJECTED':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking #${booking['id']}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Request #${booking['request_id']} • Trip #${booking['trip_id']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    booking['status'],
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (booking['status'] == 'COMPLETED')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.star_outline, size: 18),
                  label: const Text('Beri Rating'),
                  onPressed: () {
                    navKey.currentState?.pushNamed(
                      '/review',
                      arguments: {
                        'bookingId': booking['id'],
                        'reviewedId': userRole == 'JASTIPER'
                            ? booking['penitip_id']
                            : booking['jastiper_id'],
                        'reviewedName': 'User #${userRole == 'JASTIPER' ? booking['penitip_id'] : booking['jastiper_id']}',
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // TAB 2: TRIP/REQUEST
  // =========================================================================
  Widget _buildTripRequestTab() {
    if (userRole == 'JASTIPER') {
      return _buildTripsView();
    } else {
      return _buildRequestsView();
    }
  }

  Widget _buildTripsView() {
    if (myTrips.isEmpty) {
      return _buildEmptyState(
        icon: Icons.flight_takeoff,
        message: 'Belum ada trip',
        description: 'Buat trip perjalanan Anda untuk menawarkan jasa titip',
        action: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Buat Trip'),
          onPressed: () => navKey.currentState?.pushNamed('/addTrip'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: myTrips.length,
        itemBuilder: (context, index) {
          final trip = myTrips[index];
          return _buildTripCard(trip);
        },
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    final isOpen = trip['status'] == 'OPEN';
    final statusColor = isOpen ? Colors.green : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          navKey.currentState?.pushNamed('/tripDetail', arguments: trip['id']);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flight_takeoff,
                  color: statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip['destination'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${trip['date']} • Kuota: ${trip['quota']}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  trip['status'],
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: statusColor.withOpacity(0.1),
                side: BorderSide(color: statusColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestsView() {
    if (myRequests.isEmpty) {
      return _buildEmptyState(
        icon: Icons.shopping_bag_outlined,
        message: 'Belum ada request',
        description: 'Buat request untuk barang yang ingin Anda titipkan',
        action: ElevatedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Buat Request'),
          onPressed: () => navKey.currentState?.pushNamed('/addRequest'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: myRequests.length,
        itemBuilder: (context, index) {
          final request = myRequests[index];
          return _buildRequestCard(request);
        },
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    Color statusColor = Colors.orange;

    switch (request['status']) {
      case 'BOOKED':
        statusColor = Colors.blue;
        break;
      case 'FINISHED':
        statusColor = Colors.green;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          navKey.currentState
              ?.pushNamed('/requestDetail', arguments: request['id']);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.shopping_bag,
                  color: statusColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request['item_name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${request['category']} • Rp ${request['price_est']}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  request['status'],
                  style: const TextStyle(fontSize: 11),
                ),
                backgroundColor: statusColor.withOpacity(0.1),
                side: BorderSide(color: statusColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // TAB 3: RIWAYAT
  // =========================================================================
  Widget _buildHistoryTab() {
    final completedBookings = myBookings
        .where((b) =>
            b['status'] == 'COMPLETED' ||
            b['status'] == 'CANCELED' ||
            b['status'] == 'REJECTED')
        .toList();

    if (completedBookings.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        message: 'Belum ada riwayat',
        description: 'Booking yang selesai atau dibatalkan akan muncul di sini',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: completedBookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(completedBookings[index]);
      },
    );
  }

  // =========================================================================
  // EMPTY STATE
  // =========================================================================
  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    String? description,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action,
            ],
          ],
        ),
      ),
    );
  }
}