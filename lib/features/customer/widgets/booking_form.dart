/// Booking form widget embedded in the Worker detail screen.
///
/// Fields: job description (max 300 chars), date picker (≥ today),
/// time picker, and a "Book Now" button.
///
/// Requirements: 5.2–5.6
library booking_form;

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/demo_mode.dart';
import '../../../core/widgets/delayed_loading_overlay.dart';
import '../../../core/widgets/error_banner.dart';
import '../../../models/booking_input.dart';
import '../../../providers/booking_provider.dart';

class BookingForm extends ConsumerStatefulWidget {
  const BookingForm({required this.workerId, super.key});

  final String workerId;

  @override
  ConsumerState<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _jobCtrl = TextEditingController();
  DateTime _preferredDate = DateTime.now();
  TimeOfDay _preferredTime = TimeOfDay.now();
  bool _loading = false;
  String? _error;

  static const gold = Color(0xFFFFD000);
  static const deepBlack = Color(0xFF080A0F);

  @override
  void dispose() {
    _jobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: gold,
                onPrimary: deepBlack,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _preferredDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _preferredTime,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                primary: gold,
                onPrimary: deepBlack,
              ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _preferredTime = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      const customerId = kDemoCustomerId;
      final preferredDateTime = DateTime(
        _preferredDate.year,
        _preferredDate.month,
        _preferredDate.day,
        _preferredTime.hour,
        _preferredTime.minute,
      );
      final input = BookingInput(
        customerId: customerId,
        workerId: widget.workerId,
        jobDescription: _jobCtrl.text.trim(),
        preferredDate: _preferredDate,
        preferredStartTime: preferredDateTime,
      );
      final booking =
          await ref.read(bookingActionNotifierProvider.notifier).createBooking(input);
      if (!mounted) return;
      if (booking != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Booking request sent successfully!'),
            backgroundColor: Colors.green.shade800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        ref.invalidate(customerBookingsProvider(customerId));
        _jobCtrl.clear();
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('dd MMM yyyy').format(_preferredDate);
    final timeStr = _preferredTime.format(context);

    return DelayedLoadingOverlay(
      isLoading: _loading,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                  'Book This Worker',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFF5F0E0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              ErrorBanner(
                message: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _jobCtrl,
              maxLength: 300,
              maxLines: 3,
              style: const TextStyle(color: Color(0xFFF5F0E0)),
              decoration: InputDecoration(
                labelText: 'Job Description',
                alignLabelWithHint: true,
                counterStyle: const TextStyle(color: Color(0xFF666050)),
                filled: true,
                fillColor: const Color(0xFF0A0C12),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Job description is required.'
                  : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _GlassButton(
                    onPressed: _pickDate,
                    icon: Icons.calendar_today_rounded,
                    label: dateStr,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GlassButton(
                    onPressed: _pickTime,
                    icon: Icons.access_time_rounded,
                    label: timeStr,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: deepBlack,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFF080A0F),
                      ),
                    )
                  : const Icon(Icons.bookmark_add_rounded, size: 20),
              label: Text(
                _loading ? 'Booking…' : 'Book Now',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  static const gold = Color(0xFFFFD000);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gold.withValues(alpha: 0.25)),
          color: const Color(0xFF0A0C12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: gold),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFDDD8C4),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
