// ============================================
// CUSTOMER: ROUTE SEARCH SCREEN
// ============================================
// OWNER: Buumi
// This is the main customer screen — shows available bus routes
// with live seat counts that update in real-time.
//
// ALREADY WIRED UP:
// - Real-time trip stream (seats update live)
// - Route cards with seat badges
// - Tap a trip → go to booking screen
//
// BUUMI TODO:
// - Add search/filter bar at top
// - Polish the UI (colours, spacing, animations)
// - Add "Only X seats left!" urgency labels
// - Add pull-to-refresh
// ============================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/trip_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/route_card.dart';
import 'booking_form_screen.dart';

class RouteSearchScreen extends StatelessWidget {
  const RouteSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.directions_bus, size: 24),
            const SizedBox(width: 8),
            Text(
              'TiketiGo',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<TripProvider>(
        // Consumer listens to TripProvider — when seats change,
        // this widget automatically rebuilds with the new data
        builder: (context, tripProvider, child) {
          if (tripProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading routes...'),
                ],
              ),
            );
          }

          if (tripProvider.error != null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
                  const SizedBox(height: 16),
                  Text('Error: ${tripProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => tripProvider.refreshTrips(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (tripProvider.trips.isEmpty) {
            return const Center(
              child: Text('No routes available'),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Available Routes',
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '${tripProvider.trips.length} routes found · Live seat updates',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Trip list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: tripProvider.trips.length,
                  itemBuilder: (context, index) {
                    final trip = tripProvider.trips[index];
                    return RouteCard(
                      trip: trip,
                      onTap: () {
                        // Navigate to booking form
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingFormScreen(trip: trip),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
