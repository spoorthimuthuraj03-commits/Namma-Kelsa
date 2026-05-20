/// Booking providers for Namma-Kelsa.
///
/// Requirements: 5.2–5.6, 6.1–6.8, 7.1–7.6
library booking_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/demo_mode.dart';
import '../models/booking.dart';
import '../models/booking_input.dart';
import '../models/enums.dart';
import '../services/booking_service.dart';

/// Singleton [BookingService] provider.
final bookingServiceProvider =
    Provider<BookingService>((ref) => BookingService());

/// All bookings for a worker, ordered by creation date descending.
final workerBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, workerId) async {
  if (kDemoMode) {
    await Future.delayed(const Duration(milliseconds: 300));
    return demoWorkerBookings;
  }
  return ref.read(bookingServiceProvider).getBookingsForWorker(workerId);
});

/// All bookings for a customer, ordered by creation date descending.
final customerBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, customerId) async {
  if (kDemoMode) {
    await Future.delayed(const Duration(milliseconds: 300));
    return demoCustomerBookings;
  }
  return ref.read(bookingServiceProvider).getBookingsForCustomer(customerId);
});

/// A single booking by ID.
final bookingByIdProvider =
    FutureProvider.family<Booking?, String>((ref, bookingId) async {
  if (kDemoMode) {
    await Future.delayed(const Duration(milliseconds: 200));
    return getDemoBookingById(bookingId);
  }
  return ref.read(bookingServiceProvider).getBookingById(bookingId);
});

/// Notifier for create / update / cancel booking actions.
class BookingActionNotifier extends StateNotifier<AsyncValue<void>> {
  final BookingService _service;

  BookingActionNotifier(this._service) : super(const AsyncValue.data(null));

  Future<Booking?> createBooking(BookingInput input) async {
    state = const AsyncValue.loading();
    try {
      if (kDemoMode) {
        await Future.delayed(const Duration(milliseconds: 600));
        // Create a demo booking and add it to the customer list
        final newBooking = Booking(
          id: 'demo-booking-new-${DateTime.now().millisecondsSinceEpoch}',
          customerId: kDemoCustomerId,
          workerId: input.workerId,
          jobDescription: input.jobDescription,
          preferredDate: input.preferredDate,
          preferredStartTime: input.preferredStartTime,
          status: BookingStatus.pending,
          createdAt: DateTime.now(),
          customerName: kDemoCustomerName,
          workerName: getDemoWorkerProfile(input.workerId)?.fullName ?? 'Worker',
          workerPhone: getDemoWorkerProfile(input.workerId)?.phone,
          workerPhotoUrl: null,
        );
        state = const AsyncValue.data(null);
        return newBooking;
      }
      final booking = await _service.createBooking(input);
      state = const AsyncValue.data(null);
      return booking;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> updateStatus(
      String bookingId, BookingStatus status, String actorId) async {
    state = const AsyncValue.loading();
    try {
      if (kDemoMode) {
        await Future.delayed(const Duration(milliseconds: 500));
        updateDemoBookingStatus(bookingId, status);
        state = const AsyncValue.data(null);
        return;
      }
      await _service.updateBookingStatus(
        bookingId: bookingId,
        newStatus: status,
        actorId: actorId,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> cancelBooking(String bookingId, String customerId) async {
    state = const AsyncValue.loading();
    try {
      if (kDemoMode) {
        await Future.delayed(const Duration(milliseconds: 500));
        updateDemoBookingStatus(bookingId, BookingStatus.cancelled);
        state = const AsyncValue.data(null);
        return;
      }
      await _service.cancelBooking(bookingId, customerId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final bookingActionNotifierProvider =
    StateNotifierProvider<BookingActionNotifier, AsyncValue<void>>((ref) {
  return BookingActionNotifier(ref.read(bookingServiceProvider));
});
