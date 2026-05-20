/// Worker bookings screen.
///
/// Shows all bookings for the logged-in worker, sorted by creation date
/// descending, with pull-to-refresh and realtime status updates.
///
/// Requirements: 6.1, 6.2, 9.3, 9.4
library worker_bookings_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo_mode.dart';
import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../widgets/booking_request_card.dart';

class WorkerBookingsScreen extends ConsumerWidget {
  const WorkerBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingsAsync = ref.watch(workerBookingsProvider(kDemoWorkerId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'My Bookings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text(e.toString().replaceFirst('Exception: ', '')),
            ],
          ),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, size: 72, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No bookings yet',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Toggle your availability to start\nreceiving booking requests.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          // Group by status for better UX
          final pending =
              bookings.where((b) => b.status == BookingStatus.pending).toList();
          final active = bookings
              .where((b) =>
                  b.status == BookingStatus.accepted ||
                  b.status == BookingStatus.inProgress)
              .toList();
          final done = bookings
              .where((b) =>
                  b.status == BookingStatus.completed ||
                  b.status == BookingStatus.cancelled)
              .toList();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(workerBookingsProvider(kDemoWorkerId));
              await Future.delayed(const Duration(milliseconds: 400));
            },
            child: ListView(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
                bottom: 100,
              ),
              children: [
                if (pending.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Pending Requests',
                    count: pending.length,
                    color: Colors.orange,
                  ),
                  ...pending.map((b) => BookingRequestCard(booking: b)),
                ],
                if (active.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Active',
                    count: active.length,
                    color: Colors.blue,
                  ),
                  ...active.map((b) => BookingRequestCard(booking: b)),
                ],
                if (done.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Completed / Cancelled',
                    count: done.length,
                    color: Colors.grey,
                  ),
                  ...done.map((b) => BookingRequestCard(booking: b)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
