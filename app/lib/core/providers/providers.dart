import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/repositories/supabase_item_repository.dart';
import '../../data/repositories/supabase_booking_repository.dart';
import '../models.dart';

// ─── Auth state ────────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  return Supabase.instance.client.auth.currentUser;
});

// ─── Repositories ──────────────────────────────────────────────────────────

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return SupabaseItemRepository();
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return SupabaseBookingRepository();
});

// ─── Items ──────────────────────────────────────────────────────────────────

final selectedCategoryProvider = StateProvider<String>((ref) => '');
final selectedDistrictProvider = StateProvider<String>((ref) => kDistricts.first);

final itemsProvider = FutureProvider.autoDispose<List<Item>>((ref) async {
  final repo = ref.watch(itemRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final district = ref.watch(selectedDistrictProvider);
  return repo.getItems(categoryId: category, district: district);
});

final featuredItemsProvider = FutureProvider.autoDispose<List<Item>>((ref) async {
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getFeaturedItems();
});

final itemDetailProvider = FutureProvider.autoDispose.family<Item, String>((ref, id) async {
  final repo = ref.watch(itemRepositoryProvider);
  return repo.getItemById(id);
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.autoDispose<List<Item>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  final repo = ref.watch(itemRepositoryProvider);
  return repo.searchItems(query);
});

// ─── Bookings ────────────────────────────────────────────────────────────────

final userBookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getUserBookings();
});

final bookingDetailProvider = FutureProvider.autoDispose.family<Booking, String>((ref, id) async {
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getBookingById(id);
});

// ─── Create booking ──────────────────────────────────────────────────────────

class BookingDraftNotifier extends StateNotifier<BookingDraft> {
  BookingDraftNotifier() : super(const BookingDraft());

  void setDates(DateTime start, DateTime end) {
    state = state.copyWith(startDate: start, endDate: end);
  }

  void clear() {
    state = const BookingDraft();
  }
}

class BookingDraft {
  final DateTime? startDate;
  final DateTime? endDate;

  const BookingDraft({this.startDate, this.endDate});

  int get days {
    if (startDate == null || endDate == null) return 0;
    return endDate!.difference(startDate!).inDays + 1;
  }

  BookingDraft copyWith({DateTime? startDate, DateTime? endDate}) {
    return BookingDraft(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

final bookingDraftProvider = StateNotifierProvider.autoDispose<BookingDraftNotifier, BookingDraft>(
  (ref) => BookingDraftNotifier(),
);
