/// Demo mode constants, mock data, and mutable state for Namma Kelsa.
///
/// Used when running without real Supabase authentication.
library demo_mode;

import '../models/booking.dart';
import '../models/enums.dart';
import '../models/rating.dart';
import '../models/worker_profile.dart';
import '../models/worker_search_result.dart';

const bool kDemoMode = true;

const String kDemoWorkerId = 'demo-worker-001';
const String kDemoCustomerId = 'demo-customer-001';
const String kDemoWorkerName = 'Ravi Kumar';
const String kDemoCustomerName = 'Priya Sharma';
const String kDemoEmail = 'demo@namma.com';
const String kDemoPhone = '9876543210';

// ── Demo worker profiles ────────────────────────────────────────────────────

final List<WorkerProfile> demoWorkerProfiles = [
  WorkerProfile(
    id: 'demo-worker-001',
    fullName: 'Ravi Kumar',
    phone: '+919876543210',
    skills: [SkillCategory.plumber],
    hourlyRate: 250.0,
    city: 'Bangalore',
    isAvailable: true,
    averageRating: 4.8,
    completedBookingsCount: 47,
    bio: 'Experienced plumber with 8+ years in residential and commercial '
        'plumbing. Specialise in leak repairs, pipe installations, and '
        'bathroom fittings.',
    photoUrl: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?q=80&w=400',
    latitude: 12.9716,
    longitude: 77.5946,
    updatedAt: DateTime(2024, 1, 15),
  ),
  WorkerProfile(
    id: 'demo-worker-002',
    fullName: 'Suresh Reddy',
    phone: '+919887766554',
    skills: [SkillCategory.plumber, SkillCategory.electrician],
    hourlyRate: 300.0,
    city: 'Bangalore',
    isAvailable: true,
    averageRating: 4.9,
    completedBookingsCount: 83,
    bio: 'Multi-skilled professional offering plumbing and electrical '
        'services. Known for punctuality and clean workmanship.',
    photoUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=400',
    latitude: 12.9352,
    longitude: 77.6245,
    updatedAt: DateTime(2024, 2, 10),
  ),
  WorkerProfile(
    id: 'demo-worker-003',
    fullName: 'Manjunath B',
    phone: '+919765432109',
    skills: [SkillCategory.plumber, SkillCategory.mason],
    hourlyRate: 200.0,
    city: 'Bangalore',
    isAvailable: false,
    averageRating: 4.5,
    completedBookingsCount: 29,
    bio: 'Reliable plumber and mason. Available for both small repairs and '
        'large construction projects.',
    photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=400',
    latitude: 12.9580,
    longitude: 77.6480,
    updatedAt: DateTime(2024, 3, 22),
  ),
  WorkerProfile(
    id: 'demo-worker-004',
    fullName: 'Venkatesh Rao',
    phone: '+919112233445',
    skills: [SkillCategory.electrician],
    hourlyRate: 280.0,
    city: 'Bangalore',
    isAvailable: true,
    averageRating: 4.7,
    completedBookingsCount: 61,
    bio: 'Licensed electrician with expertise in wiring, panel upgrades, '
        'and appliance installations. Safety-first approach.',
    photoUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?q=80&w=400',
    latitude: 12.9900,
    longitude: 77.5700,
    updatedAt: DateTime(2024, 4, 5),
  ),
  WorkerProfile(
    id: 'demo-worker-005',
    fullName: 'Lakshmi Devi',
    phone: '+919223344556',
    skills: [SkillCategory.painter],
    hourlyRate: 180.0,
    city: 'Bangalore',
    isAvailable: true,
    averageRating: 4.6,
    completedBookingsCount: 38,
    bio: 'Professional painter specialising in interior and exterior '
        'painting. Uses premium paints and delivers smooth finishes.',
    photoUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=400',
    latitude: 12.9200,
    longitude: 77.6100,
    updatedAt: DateTime(2024, 5, 18),
  ),
];

// ── Demo search results ─────────────────────────────────────────────────────

final List<WorkerSearchResult> demoSearchResults = [
  WorkerSearchResult(
    workerId: 'demo-worker-001',
    fullName: 'Ravi Kumar',
    photoUrl: 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?q=80&w=400',
    skills: [SkillCategory.plumber],
    averageRating: 4.8,
    hourlyRate: 250.0,
    distanceKm: 2.3,
  ),
  WorkerSearchResult(
    workerId: 'demo-worker-002',
    fullName: 'Suresh Reddy',
    photoUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=400',
    skills: [SkillCategory.plumber, SkillCategory.electrician],
    averageRating: 4.9,
    hourlyRate: 300.0,
    distanceKm: 3.7,
  ),
  WorkerSearchResult(
    workerId: 'demo-worker-003',
    fullName: 'Manjunath B',
    photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=400',
    skills: [SkillCategory.plumber, SkillCategory.mason],
    averageRating: 4.5,
    hourlyRate: 200.0,
    distanceKm: 5.1,
  ),
  WorkerSearchResult(
    workerId: 'demo-worker-004',
    fullName: 'Venkatesh Rao',
    photoUrl: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?q=80&w=400',
    skills: [SkillCategory.electrician],
    averageRating: 4.7,
    hourlyRate: 280.0,
    distanceKm: 4.2,
  ),
  WorkerSearchResult(
    workerId: 'demo-worker-005',
    fullName: 'Lakshmi Devi',
    photoUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=400',
    skills: [SkillCategory.painter],
    averageRating: 4.6,
    hourlyRate: 180.0,
    distanceKm: 6.8,
  ),
];

// ── Demo ratings ────────────────────────────────────────────────────────────

final List<Rating> demoRatings = [
  Rating(
    id: 'demo-rating-001',
    bookingId: 'demo-booking-old-001',
    workerId: 'demo-worker-001',
    customerId: 'demo-customer-002',
    score: 5,
    reviewText: 'Excellent work! Fixed the leak quickly and cleanly.',
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  ),
  Rating(
    id: 'demo-rating-002',
    bookingId: 'demo-booking-old-002',
    workerId: 'demo-worker-001',
    customerId: 'demo-customer-003',
    score: 4,
    reviewText: 'Good service, arrived on time.',
    createdAt: DateTime.now().subtract(const Duration(days: 25)),
  ),
  Rating(
    id: 'demo-rating-003',
    bookingId: 'demo-booking-old-003',
    workerId: 'demo-worker-002',
    customerId: 'demo-customer-004',
    score: 5,
    reviewText:
        'Suresh is amazing — handled both plumbing and electrical in one visit.',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
];

// ── Mutable demo booking state ──────────────────────────────────────────────

final Map<String, BookingStatus> _demoBookingStatusOverrides = {};

List<Booking> _buildDemoWorkerBookings() => [
      Booking(
        id: 'demo-booking-001',
        customerId: 'demo-customer-001',
        workerId: kDemoWorkerId,
        jobDescription:
            'Fix leaking kitchen sink — water dripping under cabinet',
        preferredDate: DateTime.now().add(const Duration(days: 2)),
        preferredStartTime:
            DateTime.now().add(const Duration(days: 2, hours: 10)),
        status: _demoBookingStatusOverrides['demo-booking-001'] ??
            BookingStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        customerName: 'Priya Sharma',
        workerName: kDemoWorkerName,
        workerPhone: '+919876543210',
        workerPhotoUrl: null,
      ),
      Booking(
        id: 'demo-booking-002',
        customerId: 'demo-customer-002',
        workerId: kDemoWorkerId,
        jobDescription:
            'Install new bathroom shower fixtures and replace old taps',
        preferredDate: DateTime.now().add(const Duration(days: 5)),
        preferredStartTime:
            DateTime.now().add(const Duration(days: 5, hours: 14)),
        status: _demoBookingStatusOverrides['demo-booking-002'] ??
            BookingStatus.accepted,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        customerName: 'Ramesh Gowda',
        workerName: kDemoWorkerName,
        workerPhone: '+919876543210',
        workerPhotoUrl: null,
      ),
    ];

List<Booking> _buildDemoCustomerBookings() => [
      Booking(
        id: 'demo-booking-003',
        customerId: kDemoCustomerId,
        workerId: 'demo-worker-004',
        jobDescription: 'Repair faulty electrical outlet in bedroom',
        preferredDate: DateTime.now().add(const Duration(days: 1)),
        preferredStartTime:
            DateTime.now().add(const Duration(days: 1, hours: 9)),
        status: _demoBookingStatusOverrides['demo-booking-003'] ??
            BookingStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        customerName: kDemoCustomerName,
        workerName: 'Venkatesh Rao',
        workerPhone: '+919112233445',
        workerPhotoUrl: null,
      ),
      Booking(
        id: 'demo-booking-004',
        customerId: kDemoCustomerId,
        workerId: 'demo-worker-005',
        jobDescription: 'Paint living room and dining area walls — two coats',
        preferredDate: DateTime.now().subtract(const Duration(days: 3)),
        preferredStartTime:
            DateTime.now().subtract(const Duration(days: 3, hours: 8)),
        status: _demoBookingStatusOverrides['demo-booking-004'] ??
            BookingStatus.completed,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        customerName: kDemoCustomerName,
        workerName: 'Lakshmi Devi',
        workerPhone: '+919223344556',
        workerPhotoUrl: null,
      ),
    ];

/// Live demo bookings for worker (reflects status overrides).
List<Booking> get demoWorkerBookings => _buildDemoWorkerBookings();

/// Live demo bookings for customer (reflects status overrides).
List<Booking> get demoCustomerBookings => _buildDemoCustomerBookings();

/// Update a booking's status in the demo store.
void updateDemoBookingStatus(String bookingId, BookingStatus newStatus) {
  _demoBookingStatusOverrides[bookingId] = newStatus;
}

/// Demo booking by ID lookup (checks all demo bookings).
Booking? getDemoBookingById(String bookingId) {
  final allBookings = [...demoWorkerBookings, ...demoCustomerBookings];
  try {
    return allBookings.firstWhere((b) => b.id == bookingId);
  } catch (_) {
    return null;
  }
}

/// Demo worker profile by ID.
WorkerProfile? getDemoWorkerProfile(String workerId) {
  try {
    return demoWorkerProfiles.firstWhere((p) => p.id == workerId);
  } catch (_) {
    return null;
  }
}

/// Demo ratings for a worker.
List<Rating> getDemoRatingsForWorker(String workerId) {
  return demoRatings.where((r) => r.workerId == workerId).toList();
}

/// Demo rating for a booking.
Rating? getDemoRatingForBooking(String bookingId) {
  try {
    return demoRatings.firstWhere((r) => r.bookingId == bookingId);
  } catch (_) {
    return null;
  }
}

// ── In-memory submitted ratings (for demo session) ──────────────────────────

final List<Rating> _demoSubmittedRatings = [];

void addDemoRating(Rating rating) {
  _demoSubmittedRatings.removeWhere((r) => r.bookingId == rating.bookingId);
  _demoSubmittedRatings.add(rating);
}

Rating? getDemoSubmittedRating(String bookingId) {
  try {
    return _demoSubmittedRatings.firstWhere((r) => r.bookingId == bookingId);
  } catch (_) {
    return null;
  }
}
