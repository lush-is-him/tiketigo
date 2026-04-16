// ============================================
// ADMIN: DASHBOARD SCREEN
// ============================================
// OWNER: Lushomo
// Read-only screen showing:
// - All bookings for each trip
// - Online vs Agent split
// - Total revenue
//
// This proves to judges that TiketiGo has real operator value.
// ============================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../services/trip_service.dart';
import '../../services/booking_service.dart';
import '../../models/trip.dart';
import '../../models/booking.dart';
import '../../theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _tripService = TripService();
  final _bookingService = BookingService();

  List<Trip> _trips = [];
  List<Booking> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _trips = await _tripService.getTrips();
      _bookings = await _bookingService.getAllBookings();
    } catch (e) {
      // Handle error
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Operator Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary cards row
                    _buildSummaryCards(),
                    const SizedBox(height: 24),

                    // Bookings list
                    Text(
                      'Recent Bookings',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_bookings.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.inbox,
                                size: 48,
                                color: AppTheme.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: 12),
                            Text(
                              'No bookings yet',
                              style: GoogleFonts.inter(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bookings will appear here as customers and agents sell tickets',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._bookings.map((booking) => _buildBookingRow(booking)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCards() {
    final onlineBookings =
        _bookings.where((b) => b.bookingType == 'online').length;
    final agentBookings =
        _bookings.where((b) => b.bookingType == 'agent').length;

    // Calculate revenue — need to match bookings to trip prices
    double totalRevenue = 0;
    for (final booking in _bookings) {
      final trip = _trips.where((t) => t.id == booking.tripId).firstOrNull;
      if (trip != null) {
        totalRevenue += trip.price;
      }
    }

    return Column(
      children: [
        // Top row: Total bookings + Revenue
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Total Bookings',
                value: '${_bookings.length}',
                icon: Icons.confirmation_number,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Revenue',
                value: 'K ${totalRevenue.toStringAsFixed(0)}',
                icon: Icons.payments,
                color: AppTheme.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Bottom row: Online vs Agent
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Online',
                value: '$onlineBookings',
                icon: Icons.phone_android,
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Agent',
                value: '$agentBookings',
                icon: Icons.storefront,
                color: AppTheme.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBookingRow(Booking booking) {
    final trip = _trips.where((t) => t.id == booking.tripId).firstOrNull;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          // Type indicator
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: booking.isOnline
                  ? const Color(0xFF3B82F6).withValues(alpha: 0.1)
                  : AppTheme.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              booking.isOnline ? Icons.phone_android : Icons.storefront,
              size: 20,
              color: booking.isOnline
                  ? const Color(0xFF3B82F6)
                  : AppTheme.warning,
            ),
          ),
          const SizedBox(width: 12),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.passengerName,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${trip?.route ?? 'Unknown'} · ${DateFormat('HH:mm').format(booking.createdAt)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Ticket code
          Text(
            booking.shortCode,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.primary,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Summary card widget for the dashboard
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
