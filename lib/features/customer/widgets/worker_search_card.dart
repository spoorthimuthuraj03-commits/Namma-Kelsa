/// Worker search card displayed in the search results list.
///
/// Shows:
///   - CircleAvatar (photo or initial placeholder)
///   - Worker name
///   - Skill tags as Chip widgets
///   - Star rating (rounded to 1 decimal)
///   - Hourly rate (₹, rounded to 2 decimal)
///   - Distance (km, rounded to 1 decimal)
///   - Availability dot (green = available, grey = unavailable)
///
/// Requirements: 4.6
library worker_search_card;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';

import '../../../core/extensions.dart';
import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../models/worker_search_result.dart';

class WorkerSearchCard extends StatelessWidget {
  const WorkerSearchCard({
    required this.result,
    required this.onTap,
    super.key,
  });

  final WorkerSearchResult result;
  final VoidCallback onTap;

  static const gold = Color(0xFFFFD000);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = result.averageRating.roundToOneDecimal();
    final rate = result.hourlyRate.roundToTwoDecimal();
    final dist = result.distanceKm.roundToOneDecimal();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GyroTiltCard(
        borderRadius: 20,
        maxTiltDeg: 9,
        glowColor: gold,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: gold.withValues(alpha: 0.20)),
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
                color: const Color(0xFF0F1117).withValues(alpha: 0.80),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: onTap,
                  splashColor: gold.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Avatar ────────────────────────────────────────────
                        Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: gold.withValues(alpha: 0.35),
                                  width: 1.5,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 28,
                                backgroundColor: gold.withValues(alpha: 0.12),
                                backgroundImage: result.photoUrl != null
                                    ? NetworkImage(result.photoUrl!)
                                    : null,
                                child: result.photoUrl == null
                                    ? Text(
                                        result.fullName[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFFFD000),
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                            // Availability dot (search only returns available workers)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Colors.greenAccent.shade400,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: const Color(0xFF080A0F), width: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),

                        // ── Details ───────────────────────────────────────────
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                result.fullName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFF5F0E0),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Skill chips
                              Wrap(
                                spacing: 5,
                                runSpacing: 3,
                                children: result.skills.take(3).map((s) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: gold.withValues(alpha: 0.22)),
                                    ),
                                    child: Text(
                                      s.name,
                                      style: const TextStyle(
                                        color: Color(0xFFFFD000),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 8),
                              // Stats row
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded,
                                      size: 15, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text(
                                    '$rating',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.currency_rupee,
                                      size: 13, color: Colors.green),
                                  Text(
                                    '$rate/hr',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.location_on_outlined,
                                      size: 13,
                                      color: const Color(0xFF888070)),
                                  Text(
                                    '${dist}km',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: const Color(0xFF888070),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Color(0xFF888070)),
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
  }
}
