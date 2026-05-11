// ============================================
// BOOKING PROVIDER — State Management
// ============================================
// Manages booking state: loading/error states during booking,
// and the result (ticket code) after a successful booking.
// ============================================

import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingService _bookingService = BookingService();

  bool _isBooking = false;
  String? _error;
  Map<String, dynamic>? _lastBookingResult;
  List<Booking> _bookings = [];

  // Public getters
  bool get isBooking => _isBooking;
  String? get error => _error;
  Map<String, dynamic>? get lastBookingResult => _lastBookingResult;
  List<Booking> get bookings => _bookings;

  /// Book a seat. Called by both customer and agent screens.
  ///
  /// Returns true on success, false on failure.
  /// On success, lastBookingResult contains the ticket code.
  /// On failure, error contains the error message.
  Future<bool> bookSeat({
    required String tripId,
    required String passengerName,
    required String passengerPhone,
    required String bookingType,
    String? agentId, required int seatNumber,
  }) async {
    try {
      _isBooking = true;
      _error = null;
      notifyListeners();

      final result = await _bookingService.bookSeat(
        tripId: tripId,
        passengerName: passengerName,
        passengerPhone: passengerPhone,
        bookingType: bookingType,
        agentId: agentId,
      );

      _lastBookingResult = result;
      _isBooking = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isBooking = false;
      notifyListeners();
      return false;
    }
  }

  /// Fetch all bookings (for admin dashboard)
  Future<void> fetchAllBookings() async {
    try {
      _bookings = await _bookingService.getAllBookings();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Fetch bookings for a specific trip
  Future<void> fetchBookingsForTrip(String tripId) async {
    try {
      _bookings = await _bookingService.getBookingsForTrip(tripId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Clear the last booking result (reset for next booking)
  void clearLastBooking() {
    _lastBookingResult = null;
    _error = null;
    notifyListeners();
  }
}
