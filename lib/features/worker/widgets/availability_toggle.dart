/// Availability toggle widget for Workers.
///
/// Displays the worker's current availability as a [Switch] with a text label.
/// Uses optimistic UI: the toggle flips immediately, then reverts with an error
/// snackbar if the server update fails (Req 3.1–3.3, 3.7).
library availability_toggle;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/gyro_tilt_card.dart';
import '../../../providers/worker_provider.dart';

class AvailabilityToggle extends ConsumerWidget {
  const AvailabilityToggle({required this.workerId, super.key});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availAsync = ref.watch(availabilityNotifierProvider(workerId));

    return availAsync.when(
      loading: () => const SizedBox(
        height: 56,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.red),
        title: const Text('Could not load availability'),
        subtitle: Text(e.toString()),
      ),
      data: (isAvailable) {
        const gold = Color(0xFFFFD000);

        return GyroTiltCard(
          borderRadius: 20,
          maxTiltDeg: 8,
          glowColor: isAvailable ? Colors.green : gold,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isAvailable
                    ? Colors.green.withValues(alpha: 0.35)
                    : gold.withValues(alpha: 0.18),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  color: const Color(0xFF0F1117).withValues(alpha: 0.80),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isAvailable ? Colors.greenAccent.shade400 : Colors.grey,
                          boxShadow: [
                            if (isAvailable)
                              BoxShadow(
                                color: Colors.green.withValues(alpha: 0.5),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAvailable ? 'Available' : 'Unavailable',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isAvailable
                                    ? Colors.greenAccent.shade400
                                    : const Color(0xFF888070),
                              ),
                            ),
                            Text(
                              isAvailable
                                  ? 'You are visible to customers'
                                  : 'You are hidden from customers',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF888070),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isAvailable,
                        activeColor: Colors.greenAccent.shade400,
                        activeTrackColor: Colors.green.withValues(alpha: 0.3),
                        inactiveTrackColor: const Color(0xFF2A2418),
                        inactiveThumbColor: const Color(0xFF555040),
                        onChanged: (_) async {
                          try {
                            await ref
                                .read(availabilityNotifierProvider(workerId).notifier)
                                .toggle();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(e
                                      .toString()
                                      .replaceFirst('Exception: ', '')),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
