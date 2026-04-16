// ============================================
// AGENT SERVICE
// ============================================
// Handles agent lookup / "login" for the agent screen.
//
// THIS IS NOT REAL AUTHENTICATION.
// For the hackathon demo, an agent enters their email + PIN,
// and we look them up in the 'agents' table. If found, they're "logged in."
// In production, you'd use Supabase Auth with proper password hashing.
//
// WHY KEEP IT SIMPLE?
// The WBS says: "No real payments. Keep it simple."
// Same logic applies to agent auth — the demo needs to WORK, not be secure.
// Focus on the core feature: shared seat inventory.
// ============================================

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/agent.dart';

class AgentService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Look up an agent by email + PIN.
  /// Returns the Agent if found, null if credentials don't match.
  ///
  /// USAGE:
  /// ```dart
  /// final agent = await AgentService().loginAgent('mwamba@tiketigo.co.zm', '1234');
  /// if (agent != null) {
  ///   // Agent is "logged in" — show the sell screen
  ///   print('Welcome, ${agent.name}!');
  /// } else {
  ///   // Invalid credentials
  ///   print('Invalid email or PIN');
  /// }
  /// ```
  Future<Agent?> loginAgent(String email, String pin) async {
    final response = await _client
        .from('agents')
        .select()
        .eq('email', email)
        .eq('pin', pin)
        .maybeSingle();

    if (response == null) return null;
    return Agent.fromJson(response as Map<String, dynamic>);
  }

  /// Get all agents (for admin purposes)
  Future<List<Agent>> getAllAgents() async {
    final response = await _client
        .from('agents')
        .select()
        .order('name', ascending: true);

    return (response as List)
        .map((json) => Agent.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
