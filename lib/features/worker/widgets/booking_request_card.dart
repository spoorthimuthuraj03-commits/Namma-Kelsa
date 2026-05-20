/// Booking request card for the Worker bookings screen.
///
/// Displays customer info, truncated job description, preferred date/time,
/// booking status badge, and contextual action buttons based on status:
///   pending → Accept / Decline
///   accepted → Start
///   in_progress → Finish
///
/// Requirements: 6.1–6.8
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/demo_mode.dart';
import '../../../core/extensions.dart';
import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../models/booking.dart';
import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../../booking/widgets/booking_status_badge.dart';

class BookingRequestCard extends ConsumerStatefulWidget {
  const BookingRequestCard({required this.booking, super.key});

  final Booking booking;

  @override
  ConsumerState<BookingRequestCard> createState() => _BookingRequestCardState();
}

class _BookingRequestCardState extends ConsumerState<BookingRequestCard> {
  bool _actionLoading = false;

  Future<void> _performAction(BookingStatus newStatus) async {
    setState(() => _actionLoading = true);
    try {
      await ref
          .read(bookingActionNotifierProvider.notifier)
          .updateStatus(widget.booking.id, newStatus, kDemoWorkerId);
      // Invalidate the worker bookings list to trigger a refresh.
      ref.invalidate(workerBookingsProvider(kDemoWorkerId));
      if (mounted) {
        final label = switch (newStatus) {
          BookingStatus.accepted => 'Booking accepted',
          BookingStatus.cancelled => 'Booking declined',
          BookingStatus.inProgress => 'Job started',
          BookingStatus.completed => 'Job marked as complete',
          _ => 'Status updated',
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(label),
            backgroundColor: newStatus == BookingStatus.cancelled
                ? Colors.red
                : Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final dateStr = DateFormat('dd MMM yyyy').format(booking.preferredDate);
    final timeStr = DateFormat('hh:mm a').format(booking.preferredStartTime);

    return GyroTiltCard(
      borderRadius: 20,
      maxTiltDeg: 9,
      glowColor: const Color(0xFFFFD000),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFFD000).withValues(alpha: 0.18),
          ),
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
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: const Color(0xFF0F1117).withValues(alpha: 0.75),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => context.push('/booking/${booking.id}'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header row ────────────────────────────────────────────────
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: cs.primaryContainer.withValues(alpha: 0.7),
                          child: Text(
                            (booking.customerName ?? '?')[0].toUpperCase(),
                            style: TextStyle(
                              color: cs.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking.customerName ?? 'Customer',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '$dateStr at $timeStr',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.outline,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        BookingStatusBadge(status: booking.status),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ── Job description ───────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.25 : 0.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: isDark ? 0.1 : 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.work_outline, size: 16, color: cs.outline),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              booking.jobDescription.truncateWithEllipsis(60),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Action buttons ────────────────────────────────────────────
                    if (_actionLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      _buildActions(booking.status),
                  ],
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildActions(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Decline'),
                onPressed: () => _performAction(BookingStatus.cancelled),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Accept'),
                onPressed: () => _performAction(BookingStatus.accepted),
              ),
            ),
          ],
        );
      case BookingStatus.accepted:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Job'),
            onPressed: () => _performAction(BookingStatus.inProgress),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          ),
        );
      case BookingStatus.inProgress:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_rounded),
            label: const Text('Mark as Finished'),
            onPressed: () => _performAction(BookingStatus.completed),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
