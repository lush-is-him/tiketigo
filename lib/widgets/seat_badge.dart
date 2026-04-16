// ============================================
// SEAT BADGE WIDGET
// ============================================
// A small, colourful badge that shows the seat count.
// Changes colour based on availability:
//   - Green (6+): plenty of seats
//   - Amber (1-5): urgency — "hurry up!"
//   - Red (0): SOLD OUT
//
// Used on route cards, agent screens, and admin dashboard.
// ============================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SeatBadge extends StatelessWidget {
  final int availableSeats;
  final int totalSeats;

  const SeatBadge({
    super.key,
    required this.availableSeats,
    required this.totalSeats,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _backgroundColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            _label,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Color get _backgroundColor {
    if (availableSeats <= 0) return AppTheme.error;
    if (availableSeats <= 5) return AppTheme.warning;
    return AppTheme.accent;
  }

  IconData get _icon {
    if (availableSeats <= 0) return Icons.block;
    if (availableSeats <= 5) return Icons.warning_amber_rounded;
    return Icons.event_seat;
  }

  String get _label {
    if (availableSeats <= 0) return 'SOLD OUT';
    return '$availableSeats / $totalSeats seats';
  }
}
