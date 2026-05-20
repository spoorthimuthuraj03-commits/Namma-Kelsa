/// Worker home screen.
library worker_home_screen;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/demo_mode.dart';
import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../models/booking.dart';
import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../widgets/availability_toggle.dart';

class WorkerHomeScreen extends ConsumerWidget {
  const WorkerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final bookingsAsync = ref.watch(workerBookingsProvider(kDemoWorkerId));
    final pendingCount = bookingsAsync.valueOrNull
            ?.where((b) => b.status == BookingStatus.pending)
            .length ??
        0;
    final acceptedCount = bookingsAsync.valueOrNull
            ?.where((b) => b.status == BookingStatus.accepted)
            .length ??
        0;

    const gold = Color(0xFFFFD000);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Namma Kelsa',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: const Color(0xFFF5F0E0),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Color(0xFFF5F0E0)),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        color: gold,
        onRefresh: () async {
          ref.invalidate(workerBookingsProvider(kDemoWorkerId));
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            bottom: 100,
          ),
          children: [
            // ── Greeting card ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: GyroTiltCard(
                borderRadius: 24,
                maxTiltDeg: 10,
                glowColor: gold,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            gold.withValues(alpha: 0.25),
                            const Color(0xFF1A1400).withValues(alpha: 0.95),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: gold.withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: gold.withValues(alpha: 0.4)),
                            ),
                            child: Center(
                              child: Text(
                                kDemoWorkerName[0],
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFFD000),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, ${kDemoWorkerName.split(' ').first}! 👋',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: const Color(0xFFF5F0E0),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Plumber · Bangalore',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: const Color(0xFFAA9A70),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Availability toggle ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: AvailabilityToggle(workerId: kDemoWorkerId),
            ),

            // ── Stats row ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 14,
                      glowColor: Colors.orange,
                      child: _StatCard(
                        icon: Icons.pending_actions_rounded,
                        label: 'Pending',
                        value: '$pendingCount',
                        color: Colors.orange,
                        onTap: () => context.go('/worker/bookings'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 14,
                      glowColor: Colors.green,
                      child: _StatCard(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Accepted',
                        value: '$acceptedCount',
                        color: Colors.green,
                        onTap: () => context.go('/worker/bookings'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 14,
                      glowColor: Colors.amber,
                      child: _StatCard(
                        icon: Icons.star_rounded,
                        label: 'Rating',
                        value: '4.8',
                        color: Colors.amber,
                        onTap: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Quick actions ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Quick Actions',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 12,
                      glowColor: gold,
                      child: _ActionCard(
                        icon: Icons.calendar_today_rounded,
                        label: 'View Bookings',
                        onTap: () => context.go('/worker/bookings'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 12,
                      glowColor: gold,
                      child: _ActionCard(
                        icon: Icons.person_outline_rounded,
                        label: 'Edit Profile',
                        onTap: () => context.push('/worker/profile/edit'),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Recent bookings preview ──────────────────────────────────────
            if (bookingsAsync.valueOrNull?.isNotEmpty == true) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Requests',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
                    ),
                    TextButton(
                      onPressed: () => context.go('/worker/bookings'),
                      child: Text('See all', style: TextStyle(color: gold)),
                    ),
                  ],
                ),
              ),
              ...bookingsAsync.valueOrNull!.take(2).map(
                    (b) => GyroTiltCard(
                      borderRadius: 20,
                      maxTiltDeg: 8,
                      glowColor: gold,
                      child: _BookingPreviewTile(booking: b),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: color.withValues(alpha: 0.08),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                child: Column(
                  children: [
                    Icon(icon, color: color, size: 24),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF888070),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gold = Color(0xFFFFD000);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: const Color(0xFF0F1117).withValues(alpha: 0.6),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              splashColor: gold.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                child: Column(
                  children: [
                    Icon(icon, color: gold, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFDDD8C4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingPreviewTile extends StatelessWidget {
  const _BookingPreviewTile({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gold = Color(0xFFFFD000);

    Color statusColor;
    switch (booking.status) {
      case BookingStatus.pending:
        statusColor = Colors.orange;
        break;
      case BookingStatus.accepted:
        statusColor = Colors.blue;
        break;
      case BookingStatus.inProgress:
        statusColor = Colors.purple;
        break;
      case BookingStatus.completed:
        statusColor = Colors.green;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.18)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: const Color(0xFF0F1117).withValues(alpha: 0.75),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: CircleAvatar(
                backgroundColor: gold.withValues(alpha: 0.15),
                child: Text(
                  (booking.customerName ?? '?')[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFFFD000),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                booking.customerName ?? 'Customer',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF5F0E0),
                ),
              ),
              subtitle: Text(
                booking.jobDescription.length > 40
                    ? '${booking.jobDescription.substring(0, 40)}…'
                    : booking.jobDescription,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF888070)),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking.status.displayLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              onTap: () => context.push('/booking/${booking.id}'),
            ),
          ),
        ),
      ),
    );
  }
}
