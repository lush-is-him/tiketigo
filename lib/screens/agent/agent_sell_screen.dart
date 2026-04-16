// ============================================
// AGENT: SELL TICKET SCREEN
// ============================================
// OWNER: Kudzai
// After login, agent sees available trips and a big "Sell Ticket" button.
// When they sell, it calls the SAME book_seat() RPC as the customer screen —
// but with booking_type = 'agent' and the agent's ID attached.
//
// KUDZAI TODO:
// - Add passenger name/phone input
// - Polish the UI (large sell button, boarding-pass receipt)
// - Add "Sold Out" state handling
// ============================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/agent.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';
import '../../providers/booking_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/seat_badge.dart';
import '../../widgets/ticket_card.dart';

class AgentSellScreen extends StatefulWidget {
  final Agent agent;

  const AgentSellScreen({super.key, required this.agent});

  @override
  State<AgentSellScreen> createState() => _AgentSellScreenState();
}

class _AgentSellScreenState extends State<AgentSellScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  Trip? _selectedTrip;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sellTicket() async {
    if (_selectedTrip == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a trip first')),
      );
      return;
    }

    if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter passenger name and phone')),
      );
      return;
    }

    final bookingProvider = context.read<BookingProvider>();
    final success = await bookingProvider.bookSeat(
      tripId: _selectedTrip!.id,
      passengerName: _nameController.text.trim(),
      passengerPhone: _phoneController.text.trim(),
      bookingType: 'agent',
      agentId: widget.agent.id,
    );

    if (success && mounted) {
      // Show ticket confirmation dialog
      _showTicketDialog(bookingProvider.lastBookingResult!);
      _nameController.clear();
      _phoneController.clear();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bookingProvider.error ?? 'Sale failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _showTicketDialog(Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              TicketCard(
                route: _selectedTrip!.route,
                date: DateFormat('dd MMM yyyy').format(_selectedTrip!.departureDate),
                time: _selectedTrip!.formattedTime,
                passengerName: _nameController.text.isNotEmpty
                    ? _nameController.text
                    : 'Cash Passenger',
                ticketCode: result['ticket_code'] as String,
                bookingType: 'agent',
                busCompany: _selectedTrip!.busCompany,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Done — Next Passenger'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Agent: ${widget.agent.name}'),
        actions: [
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, _) {
          if (tripProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Terminal info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.agent.terminal,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Trip selector
                Text(
                  'Select Trip',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),

                ...tripProvider.trips.map((trip) => GestureDetector(
                      onTap: () => setState(() => _selectedTrip = trip),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedTrip?.id == trip.id
                              ? AppTheme.primary.withValues(alpha: 0.1)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedTrip?.id == trip.id
                                ? AppTheme.primary
                                : AppTheme.border,
                            width: _selectedTrip?.id == trip.id ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    trip.route,
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${trip.formattedTime} · K ${trip.price.toStringAsFixed(0)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SeatBadge(
                              availableSeats: trip.availableSeats,
                              totalSeats: trip.totalSeats,
                            ),
                          ],
                        ),
                      ),
                    )),

                const SizedBox(height: 20),

                // Passenger details
                Text(
                  'Passenger Details',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Passenger Name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 24),

                // BIG sell button
                Consumer<BookingProvider>(
                  builder: (context, bookingProvider, _) {
                    return SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: ElevatedButton.icon(
                        onPressed: bookingProvider.isBooking ? null : _sellTicket,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: bookingProvider.isBooking
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sell, size: 28),
                        label: Text(
                          bookingProvider.isBooking
                              ? 'Processing...'
                              : 'SELL TICKET — Cash',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
