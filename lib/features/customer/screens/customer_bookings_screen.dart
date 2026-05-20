/// Customer bookings screen.
///
/// Shows all bookings for the logged-in customer with real-time status updates.
///
/// Requirements: 7.1–7.3, 9.3, 9.4
library customer_bookings_screen;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/demo_mode.dart';
import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../providers/booking_provider.dart';
import '../../booking/widgets/booking_status_badge.dart';

class CustomerBookingsScreen extends ConsumerWidget {
  const CustomerBookingsScreen({super.key});

  static const gold = Color(0xFFFFD000);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingsProvider(kDemoCustomerId));
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('My Bookings'),
      ),
      body: bookingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFFD000)),
        ),
        error: (e, _) => Center(
          child: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined,
                        size: 72, color: gold.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text(
                      'No bookings yet',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF888070),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Search for workers and make a booking\nto get started.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF666050),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: gold,
            onRefresh: () async {
              ref.invalidate(customerBookingsProvider(kDemoCustomerId));
              await Future.delayed(const Duration(milliseconds: 400));
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 100),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                final dateStr = DateFormat('dd MMM yyyy')
                    .format(booking.preferredDate);
                final timeStr = DateFormat('hh:mm a')
                    .format(booking.preferredStartTime);

                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  child: GyroTiltCard(
                    borderRadius: 20,
                    maxTiltDeg: 9,
                    glowColor: gold,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: gold.withValues(alpha: 0.18)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter:
                              ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Container(
                            color: const Color(0xFF0F1117)
                                .withValues(alpha: 0.80),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              splashColor: gold.withValues(alpha: 0.08),
                              onTap: () => context
                                  .push('/booking/${booking.id}'),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    // Worker avatar
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color:
                                              gold.withValues(alpha: 0.35),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 26,
                                        backgroundColor:
                                            gold.withValues(alpha: 0.12),
                                        backgroundImage:
                                            booking.workerPhotoUrl != null
                                                ? NetworkImage(
                                                    booking.workerPhotoUrl!)
                                                : null,
                                        child:
                                            booking.workerPhotoUrl == null
                                                ? Text(
                                                    (booking.workerName ??
                                                            '?')[0]
                                                        .toUpperCase(),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: gold,
                                                    ),
                                                  )
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            booking.workerName ?? 'Worker',
                                            style: theme
                                                .textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  const Color(0xFFF5F0E0),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            booking.jobDescription.length >
                                                    35
                                                ? '${booking.jobDescription.substring(0, 35)}…'
                                                : booking.jobDescription,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color:
                                                  const Color(0xFF888070),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons
                                                    .calendar_today_outlined,
                                                size: 12,
                                                color: Color(0xFF888070),
                                              ),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  '$dateStr · $timeStr',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme.textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                    color: const Color(
                                                        0xFF888070),
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        BookingStatusBadge(
                                            status: booking.status),
                                        const SizedBox(height: 4),
                                        const Icon(Icons.chevron_right,
                                            size: 18,
                                            color: Color(0xFF888070)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
