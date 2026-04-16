// ============================================
// ROUTE CARD WIDGET
// ============================================
// Displays a single bus trip as a beautiful card.
// Shows: route, bus company, date, time, price, and live seat badge.
//
// Used in the customer route search screen and agent sell screen.
// ============================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import 'seat_badge.dart';

class RouteCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onTap;

  const RouteCard({
    super.key,
    required this.trip,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: trip.isSoldOut ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Route name + Seat badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      trip.route,
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SeatBadge(
                    availableSeats: trip.availableSeats,
                    totalSeats: trip.totalSeats,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Bus company
              Row(
                children: [
                  Icon(Icons.directions_bus,
                      size: 18, color: AppTheme.primary.withValues(alpha: 0.7)),
                  const SizedBox(width: 8),
                  Text(
                    trip.busCompany,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Date and Time
              Row(
                children: [
                  Icon(Icons.calendar_today,
                      size: 16, color: AppTheme.textSecondary.withValues(alpha: 0.7)),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('EEE, dd MMM yyyy').format(trip.departureDate),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.access_time,
                      size: 16, color: AppTheme.textSecondary.withValues(alpha: 0.7)),
                  const SizedBox(width: 6),
                  Text(
                    trip.formattedTime,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Price row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Price per seat',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  Text(
                    'K ${trip.price.toStringAsFixed(0)}',
                    style: GoogleFonts.outfit(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
