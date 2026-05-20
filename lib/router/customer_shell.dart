import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/demo_mode.dart';
import '../core/widgets/floating_orbs_background.dart';
import '../models/enums.dart';
import '../providers/booking_provider.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingsProvider(kDemoCustomerId));
    final pendingCount = bookingsAsync.valueOrNull
            ?.where((b) =>
                b.status == BookingStatus.pending || b.status == BookingStatus.accepted)
            .length ??
        0;

    return Scaffold(
      extendBody: true, // Crucial for letting body content scroll under glass bottom bar
      body: Stack(
        children: [
          const FloatingOrbsBackground(),
          shell,
        ],
      ),
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: NavigationBar(
            backgroundColor: const Color(0xFF080A0F).withValues(alpha: 0.75),
            elevation: 0,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.search_outlined),
                selectedIcon: Icon(Icons.search_rounded),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.calendar_today_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.calendar_today_rounded),
                ),
                label: 'Bookings',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
