// ============================================
// TRIP SERVICE
// ============================================
// This service handles ALL communication between the Flutter app
// and the 'trips' table in Supabase.
//
// TWO KEY METHODS:
//
// 1. getTrips() — One-time fetch. Gets the current list of trips.
//    Used when the screen first loads.
//
// 2. streamTrips() — REAL-TIME stream. Returns a Stream that
//    automatically emits new data whenever the 'trips' table changes.
//    This is THE magic feature: when Agent Mwamba sells a seat in Lusaka,
//    the customer app in Ndola sees the seat count drop INSTANTLY.
//    No refresh button. No polling. Supabase pushes the update.
//
// HOW IT WORKS UNDER THE HOOD:
// Supabase uses PostgreSQL's LISTEN/NOTIFY under the hood. When you
// call .stream(), the Supabase SDK opens a WebSocket connection.
// Any INSERT/UPDATE/DELETE on the table triggers a notification,
// and the SDK re-fetches and emits the new data.
// ============================================

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/trip.dart';

class TripService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetch all trips (one-time).
  /// Used for initial screen load.
  /// Returns trips sorted by departure date (earliest first).
  Future<List<Trip>> getTrips() async {
    final response = await _client
        .from('trips')
        .select()
        .order('departure_date', ascending: true);

    // 'response' is a List<Map<String, dynamic>> — raw JSON from Supabase.
    // We convert each map into a Trip object using Trip.fromJson().
    return (response as List)
        .map((json) => Trip.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Real-time stream of all trips.
  /// The stream emits a new List<Trip> every time ANY row in the
  /// 'trips' table changes (e.g. available_seats decremented).
  ///
  /// USAGE IN A WIDGET:
  /// ```dart
  /// StreamBuilder<List<Trip>>(
  ///   stream: TripService().streamTrips(),
  ///   builder: (context, snapshot) {
  ///     if (snapshot.hasData) {
  ///       final trips = snapshot.data!;
  ///       // Build your UI with live trip data
  ///     }
  ///   },
  /// )
  /// ```
  Stream<List<Trip>> streamTrips() {
    return _client
        .from('trips')
        .stream(primaryKey: ['id'])
        .order('departure_date', ascending: true)
        .map((data) => data
            .map((json) => Trip.fromJson(json as Map<String, dynamic>))
            .toList());
  }

  /// Get a single trip by ID
  Future<Trip?> getTripById(String tripId) async {
    final response = await _client
        .from('trips')
        .select()
        .eq('id', tripId)
        .maybeSingle();

    if (response == null) return null;
    return Trip.fromJson(response as Map<String, dynamic>);
  }
}
