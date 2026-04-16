// ============================================
// TRIP MODEL
// ============================================
// Maps to the 'trips' table in Supabase.
// Each Trip represents one bus journey (e.g. Lusaka → Ndola at 06:00).
//
// KEY FIELD: available_seats
// This is the LIVE counter. When someone books a seat (online or agent),
// the RPC function decrements this number. Both the customer app and
// the agent app read this same number — that's the single source of truth.
// ============================================

class Trip {
  final String id;
  final String route;           // e.g. 'Lusaka → Ndola'
  final DateTime departureDate; // e.g. 2026-04-20
  final String departureTime;   // e.g. '06:00:00'
  final String busCompany;      // e.g. 'Power Tools Bus Services'
  final int totalSeats;         // Total capacity (never changes)
  final int availableSeats;     // LIVE count — decrements on each booking
  final double price;           // In ZMW (Zambian Kwacha)

  Trip({
    required this.id,
    required this.route,
    required this.departureDate,
    required this.departureTime,
    required this.busCompany,
    required this.totalSeats,
    required this.availableSeats,
    required this.price,
  });

  /// Convert a Supabase JSON row → Dart Trip object.
  /// This is called automatically when you fetch data from the 'trips' table.
  /// Example JSON from Supabase:
  /// {
  ///   "id": "abc-123",
  ///   "route": "Lusaka → Ndola",
  ///   "departure_date": "2026-04-20",
  ///   "departure_time": "06:00:00",
  ///   "bus_company": "Power Tools Bus Services",
  ///   "total_seats": 10,
  ///   "available_seats": 8,
  ///   "price": 250.00
  /// }
  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      route: json['route'] as String,
      departureDate: DateTime.parse(json['departure_date'] as String),
      departureTime: json['departure_time'] as String,
      busCompany: json['bus_company'] as String,
      totalSeats: json['total_seats'] as int,
      availableSeats: json['available_seats'] as int,
      price: (json['price'] as num).toDouble(),
    );
  }

  /// How many seats have been booked so far?
  int get bookedSeats => totalSeats - availableSeats;

  /// Is this trip fully booked?
  bool get isSoldOut => availableSeats <= 0;

  /// Format departure time for display (strip seconds)
  /// '06:00:00' → '06:00'
  String get formattedTime {
    final parts = departureTime.split(':');
    return '${parts[0]}:${parts[1]}';
  }
}
