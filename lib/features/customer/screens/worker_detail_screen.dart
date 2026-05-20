/// Worker detail screen — shown when a customer taps a search result.
///
/// Displays the full worker profile: hero photo, bio, skills, rate, rating,
/// completed bookings count, list of reviews, and the [BookingForm].
///
/// Requirements: 5.1, 5.2
library worker_detail_screen;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions.dart';
import '../../../core/widgets/floating_orbs_background.dart';
import '../../../providers/worker_provider.dart';
import '../../../providers/rating_provider.dart';
import '../widgets/booking_form.dart';

class WorkerDetailScreen extends ConsumerWidget {
  const WorkerDetailScreen({required this.workerId, super.key});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(workerProfileProvider(workerId));
    final ratingsAsync = ref.watch(workerRatingsProvider(workerId));
    final theme = Theme.of(context);
    const gold = Color(0xFFFFD000);
    const deepBlack = Color(0xFF080A0F);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: deepBlack.withValues(alpha: 0.5),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 18, color: Color(0xFFF5F0E0)),
              ),
            ),
          ),
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: deepBlack.withValues(alpha: 0.4),
              child: const Text(
                'Worker Profile',
                style: TextStyle(color: Color(0xFFF5F0E0), fontWeight: FontWeight.w700, fontSize: 17),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          const FloatingOrbsBackground(),
          profileAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFD000)),
            ),
            error: (e, _) => Center(
              child: Text(
                e.toString().replaceFirst('Exception: ', ''),
                style: const TextStyle(color: Color(0xFFAA9A70)),
              ),
            ),
            data: (profile) {
              if (profile == null) {
                return const Center(child: Text('Worker not found.'));
              }
              final rating = profile.averageRating.roundToOneDecimal();

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Hero photo ────────────────────────────────────────────
                    Stack(
                      children: [
                        Container(
                          height: 280,
                          color: const Color(0xFF0F1117),
                          child: profile.photoUrl != null
                              ? Image.network(
                                  profile.photoUrl!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                )
                              : Center(
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: 100,
                                    color: gold.withValues(alpha: 0.3),
                                  ),
                                ),
                        ),
                        // Gold gradient overlay at bottom
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  deepBlack.withValues(alpha: 0.95),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.4, 1.0],
                              ),
                            ),
                          ),
                        ),
                        // Top dark gradient for status bar
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  deepBlack.withValues(alpha: 0.5),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: const [0.0, 0.25],
                              ),
                            ),
                          ),
                        ),
                        // Availability badge
                        Positioned(
                          bottom: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: profile.isAvailable
                                  ? const Color(0xFF003A00).withValues(alpha: 0.9)
                                  : const Color(0xFF1A1A1A).withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: profile.isAvailable
                                    ? Colors.green.shade400
                                    : const Color(0xFF444444),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              profile.isAvailable ? '● Available' : '○ Unavailable',
                              style: TextStyle(
                                color: profile.isAvailable ? Colors.green.shade400 : Colors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // ── Info section ──────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFF5F0E0),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.city,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF888070),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Stats row
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _statChip(Icons.star_rounded, '$rating', Colors.amber),
                              _statChip(
                                Icons.currency_rupee,
                                '${profile.hourlyRate.roundToTwoDecimal()}/hr',
                                Colors.green,
                              ),
                              _statChip(
                                Icons.check_circle_outline,
                                '${profile.completedBookingsCount} jobs',
                                gold,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Skills chips
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: profile.skills.map((s) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: gold.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: gold.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Text(
                                  s.name,
                                  style: const TextStyle(
                                    color: Color(0xFFFFD000),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          // Bio
                          if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _glassSection(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'About',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: gold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    profile.bio!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFBBB5A0),
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 24),

                          // Booking form wrapped in glass
                          _glassSection(
                            child: BookingForm(workerId: workerId),
                          ),

                          const SizedBox(height: 24),

                          // Reviews
                          Text(
                            'Reviews',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFF5F0E0),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ratingsAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(color: Color(0xFFFFD000)),
                            ),
                            error: (e, _) => Text(
                              'Could not load reviews: $e',
                              style: const TextStyle(color: Color(0xFF888070)),
                            ),
                            data: (ratings) {
                              if (ratings.isEmpty) {
                                return Text(
                                  'No reviews yet.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF666050),
                                  ),
                                );
                              }
                              return Column(
                                children: ratings.map((r) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: gold.withValues(alpha: 0.12),
                                      ),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                        child: Container(
                                          color: const Color(0xFF0F1117).withValues(alpha: 0.75),
                                          padding: const EdgeInsets.all(14),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: List.generate(
                                                  5,
                                                  (i) => Icon(
                                                    i < r.score
                                                        ? Icons.star_rounded
                                                        : Icons.star_outline_rounded,
                                                    size: 16,
                                                    color: Colors.amber,
                                                  ),
                                                ),
                                              ),
                                              if (r.reviewText != null && r.reviewText!.isNotEmpty) ...[
                                                const SizedBox(height: 6),
                                                Text(
                                                  r.reviewText!,
                                                  style: theme.textTheme.bodyMedium?.copyWith(
                                                    color: const Color(0xFFBBB5A0),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _glassSection({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFD000).withValues(alpha: 0.15),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: const Color(0xFF0F1117).withValues(alpha: 0.75),
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
