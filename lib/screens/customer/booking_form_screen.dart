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

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/trip.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/seat_badge.dart';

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
  bool _showTicket = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _bookSeat() async {
    if (!_formKey.currentState!.validate()) return;

    final bookingProvider = context.read<BookingProvider>();
    final success = await bookingProvider.bookSeat(
      tripId: widget.trip.id,
      passengerName: _nameController.text.trim(),
      passengerPhone: _phoneController.text.trim(),
      bookingType: 'online',
    );

    if (success && mounted) {
      setState(() => _showTicket = true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.error ?? 'Booking failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Seat'),
      ),
      body: _showTicket ? _buildTicketView() : _buildFormView(trip),
    );
  }

  Widget _buildFormView(Trip trip) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Trip summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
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
                  '${trip.busCompany} · ${DateFormat('EEE, dd MMM').format(trip.departureDate)} · ${trip.formattedTime}',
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
          ),

          const SizedBox(height: 24),

          // Booking form
          Text(
            'Passenger Details',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline),
                    hintText: 'e.g. John Banda',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter passenger name';
                    }
                    return null;
                  },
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
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter phone number';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Pay button (simulated — no real payment)
          Consumer<BookingProvider>(
            builder: (context, bookingProvider, _) {
              return SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: bookingProvider.isBooking ? null : _bookSeat,
                  icon: bookingProvider.isBooking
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
                    bookingProvider.isBooking
                        ? 'Booking...'
                        : 'Pay K ${trip.price.toStringAsFixed(0)} with Airtel Money',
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
        ],
      ),
    );
  }

  Widget _buildTicketView() {
    final result = context.read<BookingProvider>().lastBookingResult;
    if (result == null) return const Center(child: Text('Error loading ticket'));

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
            child: const Icon(
              Icons.check_circle,
              size: 64,
              color: AppTheme.accent,
            ),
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
            '${result['seats_remaining']} seats remaining',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // Boarding pass ticket card
          TicketCard(
            route: widget.trip.route,
            date: DateFormat('dd MMM yyyy').format(widget.trip.departureDate),
            time: widget.trip.formattedTime,
            passengerName: _nameController.text.trim(),
            ticketCode: result['ticket_code'] as String,
            bookingType: 'online',
            busCompany: widget.trip.busCompany,
          ),

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<BookingProvider>().clearLastBooking();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to Routes'),
            ),
          ),
        ],
      ),
    );
  }
}
