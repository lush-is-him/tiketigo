// ============================================
// TIKETIGO — Main App Entry Point
// ============================================
// This is where everything starts.
//
// WHAT THIS FILE DOES:
// 1. Initializes Supabase (connects to your cloud database)
// 2. Sets up Providers (state management for trips + bookings)
// 3. Creates the app shell with bottom navigation
// 4. Routes to Customer, Agent, and Admin screens
//
// ARCHITECTURE:
// The app has 3 "tabs" via bottom navigation:
//   🎫 Customer — search routes, book seats (Buumi builds)
//   🏢 Agent — sell tickets at terminal (Kudzai builds)
//   📊 Admin — dashboard for operators (Lushomo builds)
// ============================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'config/supabase_config.dart';
import 'providers/trip_provider.dart';
import 'providers/booking_provider.dart';
import 'theme/app_theme.dart';

// Screen imports
import 'screens/customer/route_search_screen.dart';
import 'screens/agent/agent_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';

/// Quick access to the Supabase client anywhere in the app.
/// Usage: supabase.from('trips').select()
final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Supabase — this single line connects your app
  // to the live PostgreSQL database in the cloud
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const TiketiGoApp());
}

class TiketiGoApp extends StatelessWidget {
  const TiketiGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider wraps the entire app so ALL screens can
    // access trip and booking data without passing it manually.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: MaterialApp(
        title: 'TiketiGo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppShell(),
      ),
    );
  }
}

/// The main app shell with bottom navigation.
/// Three tabs: Customer, Agent, Admin
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  // The three main screens
  final List<Widget> _screens = const [
    RouteSearchScreen(),   // Tab 0: Customer (Buumi)
    AgentLoginScreen(),    // Tab 1: Agent (Kudzai)
    AdminDashboardScreen(), // Tab 2: Admin (Lushomo)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search, color: AppTheme.primary),
            label: 'Book',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: AppTheme.primary),
            label: 'Agent',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: AppTheme.primary),
            label: 'Admin',
          ),
        ],
      ),
    );
  }
}
