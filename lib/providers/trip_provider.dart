// ============================================
// TRIP PROVIDER — State Management
// ============================================
// This provider manages the state of trips across the app.
// It uses ChangeNotifier (part of Flutter's Provider package).
//
// WHAT DOES A PROVIDER DO?
// Think of it as a "live data holder." When the data changes,
// every widget listening to this provider automatically rebuilds.
//
// EXAMPLE: When an agent sells a seat, the real-time stream fires,
// the provider updates its trips list, and every widget showing
// seat counts re-renders with the new number. No manual setState needed.
// ============================================

import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../services/trip_service.dart';

class TripProvider extends ChangeNotifier {
  final TripService _tripService = TripService();

  List<Trip> _trips = [];
  bool _isLoading = true;
  String? _error;

  // Public getters — widgets read these
  List<Trip> get trips => _trips;
  bool get isLoading => _isLoading;
  String? get error => _error;

  TripProvider() {
    // Start listening to real-time updates immediately
    _listenToTrips();
  }

  /// Subscribe to the real-time trip stream.
  /// Every time a seat is booked/cancelled, this fires
  /// and all listening widgets update automatically.
  void _listenToTrips() {
    _tripService.streamTrips().listen(
      (trips) {
        _trips = trips;
        _isLoading = false;
        _error = null;
        notifyListeners(); // Tell all widgets to rebuild
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Manual refresh (pull-to-refresh)
  Future<void> refreshTrips() async {
    try {
      _isLoading = true;
      notifyListeners();

      _trips = await _tripService.getTrips();
      _isLoading = false;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
    }
    notifyListeners();
  }
}
