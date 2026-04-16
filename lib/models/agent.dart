// ============================================
// AGENT MODEL
// ============================================
// Maps to the 'agents' table in Supabase.
// An agent is a terminal staff member who sells physical bus tickets.
//
// In the demo, there's one agent: 'Agent Mwamba' at Lusaka terminal.
// They log in with email + PIN (simple demo auth, not production-grade).
//
// When an agent sells a ticket, the same book_seat() RPC is called,
// but with booking_type = 'agent' and the agent's ID attached.
// ============================================

class Agent {
  final String id;
  final String name;       // e.g. 'Agent Mwamba'
  final String email;      // e.g. 'mwamba@tiketigo.co.zm'
  final String terminal;   // e.g. 'Lusaka Intercity Bus Terminal'

  Agent({
    required this.id,
    required this.name,
    required this.email,
    required this.terminal,
  });

  /// Convert Supabase JSON → Dart Agent object
  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      terminal: json['terminal'] as String,
    );
  }
}
