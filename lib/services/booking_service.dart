// ============================================
// BOOKING SERVICE
// ============================================
// This service handles ALL booking operations.
// It's used by BOTH the customer screen and the agent screen.
//
// THE CORE METHOD: bookSeat()
// This calls the 'book_seat' RPC function you created in Supabase.
// That function runs as an atomic database transaction:
//   1. Locks the trip row (prevents race conditions)
//   2. Checks if seats > 0
//   3. Decrements available_seats by 1
//   4. Inserts a booking record with a unique ticket_code
//   5. Returns the ticket code + remaining seats
//
// WHY RPC (Remote Procedure Call)?
// If we used a normal INSERT + UPDATE, two people could read
// available_seats = 1 at the same time, both think there's a seat,
// and both book — creating seat 0 and seat -1. The RPC function
// uses FOR UPDATE locking to prevent this. Database handles concurrency.
// ============================================

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';

class BookingService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Book a seat on a trip.
  ///
  /// This is the SINGLE function used for ALL bookings:
  /// - Customer books online → bookingType = 'online', agentId = null
  /// - Agent sells at terminal → bookingType = 'agent', agentId = agent's UUID
  ///
  /// Returns a Map with: booking_id, ticket_code, seats_remaining, status
  /// Throws an error if trip is sold out.
  ///
  /// EXAMPLE:
  /// ```dart
  /// final result = await BookingService().bookSeat(
  ///   tripId: 'abc-123',
  ///   passengerName: 'John Banda',
  ///   passengerPhone: '+260971234567',
  ///   bookingType: 'online',
  /// );
  /// print(result['ticket_code']); // → 'a1b2c3d4-...'
  /// print(result['seats_remaining']); // → 9
  /// ```
  Future<Map<String, dynamic>> bookSeat({
    required String tripId,
    required String passengerName,
    required String passengerPhone,
    required String bookingType, // 'online' or 'agent'
    String? agentId,
  }) async {
    final response = await _client.rpc('book_seat', params: {
      'p_trip_id': tripId,
      'p_passenger_name': passengerName,
      'p_passenger_phone': passengerPhone,
      'p_booking_type': bookingType,
      'p_agent_id': agentId,
    });

    // The RPC returns a JSON object with booking details
    return response as Map<String, dynamic>;
  }

  /// Get all bookings for a specific trip.
  /// Used by the admin dashboard to show who's booked on each trip.
  Future<List<Booking>> getBookingsForTrip(String tripId) async {
    final response = await _client
        .from('bookings')
        .select()
        .eq('trip_id', tripId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Booking.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Get ALL bookings across all trips.
  /// Used by the admin dashboard for the full overview.
  Future<List<Booking>> getAllBookings() async {
    final response = await _client
        .from('bookings')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Booking.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Stream bookings in real-time (for live dashboard updates)
  Stream<List<Booking>> streamBookingsForTrip(String tripId) {
    return _client
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('trip_id', tripId)
        .order('created_at', ascending: false)
        .map((data) => data
            .map((json) => Booking.fromJson(json as Map<String, dynamic>))
            .toList());
  }
}
