/// Booking detail screen — shows full booking information.
///
/// Requirements: 5.1, 7.4, 7.5, 7.6, 8.1
library booking_detail_screen;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/demo_mode.dart';
import '../../../core/widgets/floating_orbs_background.dart';
import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../widgets/booking_status_badge.dart';
import '../widgets/rating_prompt_card.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookingAsync = ref.watch(bookingByIdProvider(bookingId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Booking Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: Stack(
        children: [
          const FloatingOrbsBackground(),
          bookingAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Text(e.toString().replaceFirst('Exception: ', '')),
            ),
            data: (booking) {
              if (booking == null) {
                return const Center(child: Text('Booking not found.'));
              }

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(bookingByIdProvider(bookingId));
                  await Future.delayed(const Duration(milliseconds: 400));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
                    bottom: 120,
                    left: 20,
                    right: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Status banner ────────────────────────────────────────
                      _StatusBanner(status: booking.status),
                      const SizedBox(height: 20),

                      // ── Worker info card ─────────────────────────────────────
                      _InfoSection(
                        title: 'Worker',
                        children: [
                          _InfoRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Name',
                            value: booking.workerName ?? 'Unknown',
                          ),
                          if (booking.status == BookingStatus.accepted &&
                              booking.workerPhone != null)
                            _InfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Phone',
                              value: booking.workerPhone!,
                              highlight: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ── Job details card ─────────────────────────────────────
                      _InfoSection(
                        title: 'Job Details',
                        children: [
                          _InfoRow(
                            icon: Icons.work_outline_rounded,
                            label: 'Description',
                            value: booking.jobDescription,
                          ),
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Date',
                            value: DateFormat('EEEE, dd MMM yyyy')
                                .format(booking.preferredDate),
                          ),
                          _InfoRow(
                            icon: Icons.access_time_outlined,
                            label: 'Time',
                            value: DateFormat('hh:mm a')
                                .format(booking.preferredStartTime),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Cancel button (customer, pending only) ───────────────
                      if (booking.status == BookingStatus.pending) ...[
                        _CancelButton(bookingId: bookingId),
                        const SizedBox(height: 16),
                      ],

                      // ── Rating prompt (customer, completed bookings) ──────────
                      if (booking.status == BookingStatus.completed) ...[
                        RatingPromptCard(booking: booking),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (color, icon, message) = switch (status) {
      BookingStatus.pending => (
          Colors.orange,
          Icons.pending_actions_rounded,
          'Awaiting worker response'
        ),
      BookingStatus.accepted => (
          Colors.blue,
          Icons.thumb_up_rounded,
          'Worker has accepted your booking'
        ),
      BookingStatus.inProgress => (
          Colors.purple,
          Icons.construction_rounded,
          'Job is currently in progress'
        ),
      BookingStatus.completed => (
          Colors.green,
          Icons.check_circle_rounded,
          'Job completed successfully'
        ),
      BookingStatus.cancelled => (
          Colors.red,
          Icons.cancel_rounded,
          'This booking was cancelled'
        ),
    };

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.25 : 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isDark ? 0.06 : 0.01),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            color: color.withValues(alpha: isDark ? 0.08 : 0.05),
            child: Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BookingStatusBadge(status: status),
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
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
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.outline,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.15 : 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.1 : 0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: isDark
                    ? const Color(0xFF0F111A).withValues(alpha: 0.4)
                    : Colors.white.withValues(alpha: 0.55),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(children: children),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: highlight ? cs.primary : cs.outline),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.outline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: highlight ? cs.primary : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelButton extends ConsumerStatefulWidget {
  const _CancelButton({required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<_CancelButton> createState() => _CancelButtonState();
}

class _CancelButtonState extends ConsumerState<_CancelButton> {
  bool _loading = false;

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
            'Are you sure you want to cancel this booking? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _loading = true);
    try {
      await ref
          .read(bookingActionNotifierProvider.notifier)
          .cancelBooking(widget.bookingId, kDemoCustomerId);
      ref.invalidate(bookingByIdProvider(widget.bookingId));
      ref.invalidate(customerBookingsProvider(kDemoCustomerId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Booking cancelled.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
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
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.cancel_outlined, color: Colors.red),
      label: const Text('Cancel Booking',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Colors.red, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      onPressed: _loading ? null : _cancel,
    );
  }
}
