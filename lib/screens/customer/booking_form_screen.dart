// ============================================
// CUSTOMER: BOOKING FORM SCREEN
// ============================================
// OWNER: Buumi
// Shown when a customer taps a route card.
// Collects passenger name + phone, then calls bookSeat().
//
// BUUMI TODO:
// - Add simulated "Pay with Airtel Money" button
// - Polish form (validation, error messages)
// - Add route summary at top
// ============================================
// ============================================
// CUSTOMER: BOOKING FORM SCREEN
// ============================================
// IMPROVEMENTS:
// ✅ Zambian phone number validation (09xx / 07xx)
// ✅ Two-step flow: validate → confirm sheet → book
// ✅ Extracted _TripSummaryCard into own widget
// ✅ Safe null handling on lastBookingResult
// ✅ mounted guard at top of async _bookSeat()
// ✅ Seat selection grid (4-across bus layout)
// ✅ Separated payment button from booking logic
// ============================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/trip.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/seat_badge.dart';

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class BookingFormScreen extends StatefulWidget {
  final Trip trip;

  const BookingFormScreen({super.key, required this.trip});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  /// Seat grid: null means no seat chosen yet.
  int? _selectedSeatNumber;
  bool _showTicket = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Validation helpers
  // -------------------------------------------------------------------------

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the passenger name';
    }
    if (value.trim().split(' ').length < 2) {
      return 'Please enter full name (first and last)';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a phone number';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^(09|07)\d{8}$').hasMatch(digits)) {
      return 'Enter a valid Zambian number (e.g. 0971234567)';
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // Step 1 – Validate form fields and chosen seat, then show confirm sheet
  // -------------------------------------------------------------------------

  void _onPayPressed() {
    // Validate form first
    if (!_formKey.currentState!.validate()) return;

    // Validate seat selection
    if (_selectedSeatNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a seat before continuing'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    _showConfirmationSheet();
  }

  // -------------------------------------------------------------------------
  // Step 2 – Confirmation bottom sheet
  // -------------------------------------------------------------------------

  void _showConfirmationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ConfirmationSheet(
        trip: widget.trip,
        passengerName: _nameController.text.trim(),
        passengerPhone: _phoneController.text.trim(),
        seatNumber: _selectedSeatNumber!,
        onConfirm: _bookSeat,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Step 3 – Execute booking
  // -------------------------------------------------------------------------

  Future<void> _bookSeat() async {
    // Early mounted guard before async work
    if (!mounted) return;

    Navigator.pop(context); // close confirmation sheet

    final bookingProvider = context.read<BookingProvider>();

    final success = await bookingProvider.bookSeat(
      tripId: widget.trip.id,
      passengerName: _nameController.text.trim(),
      passengerPhone: _phoneController.text.trim(),
      seatNumber: _selectedSeatNumber!,
      bookingType: 'online',
    );

    // Guard again after await
    if (!mounted) return;

    if (success) {
      setState(() => _showTicket = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.error ?? 'Booking failed. Please try again.'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  // Build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Seat'),
      ),
      body: _showTicket ? _buildTicketView() : _buildFormView(),
    );
  }

  // Form view

  Widget _buildFormView() {
    final trip = widget.trip;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Trip summary ────────────────────────────────────────────────
          _TripSummaryCard(trip: trip),

          const SizedBox(height: 28),

          // ── Seat selection ──────────────────────────────────────────────
          Text(
            'Select a Seat',
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap an available seat (green = free, grey = taken)',
            style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          _SeatGrid(
            totalSeats: trip.totalSeats,
            availableSeats: trip.availableSeats,
            selectedSeat: _selectedSeatNumber,
            onSeatSelected: (seat) => setState(() => _selectedSeatNumber = seat),
          ),

          const SizedBox(height: 28),

          // ── Passenger details ───────────────────────────────────────────
          Text(
            'Passenger Details',
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                    hintText: 'e.g. John Banda',
                  ),
                  validator: _validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                    hintText: 'e.g. 0971234567',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: _validatePhone,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ── Pay button ──────────────────────────────────────────────────
          Consumer<BookingProvider>(
            builder: (context, bookingProvider, _) {
              final isLoading = bookingProvider.isBooking;
              return SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _onPayPressed,
                  icon: isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.payment),
                  label: Text(
                    isLoading
                        ? 'Processing...'
                        : 'Continue – K ${trip.price.toStringAsFixed(0)}',
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),
          Center(
            child: Text(
              'Simulated payment — no real charge',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Ticket / success view
  // -------------------------------------------------------------------------

  Widget _buildTicketView() {
    final bookingProvider = context.read<BookingProvider>();
    final result = bookingProvider.lastBookingResult;

    if (result == null) {
      return const Center(child: Text('Error loading ticket. Please try again.'));
    }

    // Safe extraction with fallback values
    final ticketCode = result['ticket_code']?.toString() ?? 'N/A';
    final seatsRemaining = result['seats_remaining']?.toString() ?? '—';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Success icon
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, size: 64, color: AppTheme.accent),
          ),
          const SizedBox(height: 16),
          Text(
            'Booking Confirmed!',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.accent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$seatsRemaining seats remaining on this trip',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),

          // Boarding pass
          TicketCard(
            route: widget.trip.route,
            date: DateFormat('dd MMM yyyy').format(widget.trip.departureDate),
            time: widget.trip.formattedTime,
            passengerName: _nameController.text.trim(),
            ticketCode: ticketCode,
            bookingType: 'online',
            busCompany: widget.trip.busCompany,
            seatNumber: _selectedSeatNumber!, // pass seat to ticket card
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                bookingProvider.clearLastBooking();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Routes'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ===========================================================================
// _TripSummaryCard  –  extracted widget
// ===========================================================================

class _TripSummaryCard extends StatelessWidget {
  final Trip trip;

  const _TripSummaryCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trip.route,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${trip.busCompany} · '
                '${DateFormat('EEE, dd MMM').format(trip.departureDate)} · '
                '${trip.formattedTime}',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SeatBadge(
                availableSeats: trip.availableSeats,
                totalSeats: trip.totalSeats,
              ),
              Text(
                'K ${trip.price.toStringAsFixed(0)}',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// _SeatGrid  –  4-across bus seat layout
// ===========================================================================

class _SeatGrid extends StatelessWidget {
  final int totalSeats;
  final int availableSeats;
  final int? selectedSeat;
  final ValueChanged<int> onSeatSelected;

  const _SeatGrid({
    required this.totalSeats,
    required this.availableSeats,
    required this.selectedSeat,
    required this.onSeatSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Seats taken = total - available. We treat the last N seats as taken
    // so the grid looks realistic. In production, pass a Set<int> of takenSeatNumbers
    // from the backend instead.
    final takenCount = totalSeats - availableSeats;
    final takenSeats = List.generate(takenCount, (i) => i + 1).toSet();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: Colors.grey.shade300, label: 'Taken'),
              const SizedBox(width: 16),
              _LegendDot(color: Colors.green.shade400, label: 'Available'),
              const SizedBox(width: 16),
              _LegendDot(color: AppTheme.primary, label: 'Selected'),
            ],
          ),
          const SizedBox(height: 16),

          // Driver row
          Row(
            children: [
              const Icon(Icons.directions_bus, size: 20, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                'Driver',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const Divider(height: 20),

          // Seat grid – 4 columns with aisle gap between cols 2 and 3
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 6,
              mainAxisSpacing: 8,
              childAspectRatio: 1.1,
            ),
            itemCount: totalSeats,
            itemBuilder: (context, index) {
              final seatNumber = index + 1;
              final isTaken = takenSeats.contains(seatNumber);
              final isSelected = selectedSeat == seatNumber;

              // Aisle gap: visually shift col 3 & 4 (index 2 & 3 in each row)
              final colInRow = index % 4;
              final needsAisleGap = colInRow == 2;

              return Padding(
                padding: EdgeInsets.only(left: needsAisleGap ? 10 : 0),
                child: GestureDetector(
                  onTap: isTaken ? null : () => onSeatSelected(seatNumber),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isTaken
                          ? Colors.grey.shade300
                          : isSelected
                          ? AppTheme.primary
                          : Colors.green.shade400,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: isSelected
                          ? [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '$seatNumber',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isTaken ? Colors.grey.shade500 : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}

// ===========================================================================
// _ConfirmationSheet  –  step-2 review before payment
// ===========================================================================

class _ConfirmationSheet extends StatelessWidget {
  final Trip trip;
  final String passengerName;
  final String passengerPhone;
  final int seatNumber;
  final VoidCallback onConfirm;

  const _ConfirmationSheet({
    required this.trip,
    required this.passengerName,
    required this.passengerPhone,
    required this.seatNumber,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Confirm Your Booking',
            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Please review before paying',
            style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),

          // Summary rows
          _SummaryRow(label: 'Route', value: trip.route),
          _SummaryRow(
            label: 'Date & Time',
            value: '${DateFormat('EEE, dd MMM yyyy').format(trip.departureDate)} · ${trip.formattedTime}',
          ),
          _SummaryRow(label: 'Bus Company', value: trip.busCompany),
          _SummaryRow(label: 'Seat', value: 'Seat $seatNumber'),
          _SummaryRow(label: 'Passenger', value: passengerName),
          _SummaryRow(label: 'Phone', value: passengerPhone),
          const Divider(height: 28),
          _SummaryRow(
            label: 'Total Amount',
            value: 'K ${trip.price.toStringAsFixed(0)}',
            highlight: true,
          ),

          const SizedBox(height: 24),

          // Confirm button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: onConfirm,
              icon: const Icon(Icons.mobile_friendly),
              label: Text(
                'Pay K ${trip.price.toStringAsFixed(0)} with Airtel Money',
                style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Cancel
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Go back and edit',
                style: GoogleFonts.inter(color: AppTheme.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: highlight ? 18 : 14,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                color: highlight ? AppTheme.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}