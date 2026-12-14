import 'package:flutter/material.dart';
import '../auth_and_archive/archive_profile_screen.dart';
import '../theme/app_theme.dart';
import '../trip_tools/packing_list_screen.dart';
import 'trips_home_screen.dart';
import 'wishlist_places_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    TripsHomeScreen(),
    WishlistPlacesScreen(),
    TripToolsHubScreen(),
    ArchiveProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.flight_takeoff_rounded),
            label: 'Ուղևորություններ',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_rounded),
            label: 'Ցանկալի վայրեր',
          ),
          NavigationDestination(
            icon: Icon(Icons.backpack_rounded),
            label: 'Իրեր և Բյուջե',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: 'Արխիվ / Պրոֆիլ',
          ),
        ],
      ),
    );
  }
}