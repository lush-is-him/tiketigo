// ============================================
// BOOKING MODEL
// ============================================
// Maps to the 'bookings' table in Supabase.
// Every ticket sold — whether online by a customer or in-person by an agent —
// creates one row in this table.
//
// KEY FIELDS:
// - booking_type: 'online' or 'agent' — lets the admin dashboard split revenue
// - ticket_code: UUID — the unique code on the passenger's ticket
// - agent_id: NULL for online bookings, set for agent sales
// ============================================

class Booking {
  final String id;
  final String tripId;
  final String passengerName;
  final String passengerPhone;
  final String bookingType;    // 'online' or 'agent'
  final String ticketCode;     // Unique ticket identifier (UUID)
  final String status;         // 'confirmed' or 'cancelled'
  final String? agentId;       // Only set for agent bookings
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.tripId,
    required this.passengerName,
    required this.passengerPhone,
    required this.bookingType,
    required this.ticketCode,
    required this.status,
    this.agentId,
    required this.createdAt,
  });

  /// Convert Supabase JSON → Dart Booking object
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      passengerName: json['passenger_name'] as String,
      passengerPhone: json['passenger_phone'] as String,
      bookingType: json['booking_type'] as String,
      ticketCode: json['ticket_code'] as String,
      status: json['status'] as String,
      agentId: json['agent_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Was this booked by a customer online?
  bool get isOnline => bookingType == 'online';

  /// Was this sold by a terminal agent?
  bool get isAgent => bookingType == 'agent';

  /// Short ticket code for display (first 8 chars)
  /// 'a1b2c3d4-e5f6-7890-abcd-ef1234567890' → 'A1B2C3D4'
  String get shortCode => ticketCode.substring(0, 8).toUpperCase();
}
