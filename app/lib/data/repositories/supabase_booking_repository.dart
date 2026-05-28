import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models.dart';
import 'booking_repository.dart';

class SupabaseBookingRepository implements BookingRepository {
  final _client = Supabase.instance.client;

  @override
  Future<List<Booking>> getUserBookings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('bookings')
        .select('*, items(*, profiles!owner_id(name, avatar_url, trust_score))')
        .or('renter_id.eq.$userId,owner_id.eq.$userId')
        .order('created_at', ascending: false);

    return (data as List).map((e) => _fromMap(e)).toList();
  }

  @override
  Future<Booking> getBookingById(String id) async {
    final data = await _client
        .from('bookings')
        .select('*, items(*, profiles!owner_id(name, avatar_url, trust_score))')
        .eq('id', id)
        .single();
    return _fromMap(data);
  }

  @override
  Future<Booking> createBooking({
    required Item item,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final days = endDate.difference(startDate).inDays + 1;
    final total = days * item.pricePerDay;

    final data = await _client.from('bookings').insert({
      'item_id': item.id,
      'renter_id': userId,
      'owner_id': item.id,
      'start_date': startDate.toIso8601String().substring(0, 10),
      'end_date': endDate.toIso8601String().substring(0, 10),
      'total_amount': total,
      'deposit_amount': item.deposit,
      'status': 'pending',
    }).select().single();

    return _fromMap(data, item: item);
  }

  @override
  Future<void> confirmHandover(String bookingId) async {
    final userId = _client.auth.currentUser!.id;
    final booking = await getBookingById(bookingId);

    final isRenter = booking.item.id == userId;
    await _client.from('bookings').update({
      if (isRenter) 'renter_confirmed': true else 'owner_confirmed': true,
    }).eq('id', bookingId);
  }

  @override
  Future<void> confirmReturn(String bookingId) async {
    await _client.from('bookings').update({
      'status': 'return_confirmed',
      'renter_confirmed': true,
      'owner_confirmed': true,
    }).eq('id', bookingId);
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await _client.from('bookings')
        .update({'status': 'cancelled'})
        .eq('id', bookingId);
  }

  Booking _fromMap(Map<String, dynamic> map, {Item? item}) {
    final itemData = map['items'] as Map<String, dynamic>?;
    final bookingItem = item ?? _itemFromMap(itemData ?? {});

    final statusMap = {
      'pending': BookingStatus.pending,
      'confirmed': BookingStatus.confirmed,
      'ready_for_handover': BookingStatus.confirmed,
      'handover_confirmed': BookingStatus.inProgress,
      'active': BookingStatus.active,
      'return_pending': BookingStatus.returning,
      'return_confirmed': BookingStatus.completed,
      'completed': BookingStatus.completed,
      'cancelled': BookingStatus.cancelled,
      'disputed': BookingStatus.disputed,
    };

    return Booking(
      id: map['id'] as String,
      item: bookingItem,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      status: statusMap[map['status']] ?? BookingStatus.pending,
      totalAmount: (map['total_amount'] as num).toDouble(),
      depositAmount: map['deposit_amount'] != null
          ? (map['deposit_amount'] as num).toDouble()
          : null,
    );
  }

  Item _itemFromMap(Map<String, dynamic> map) {
    final owner = map['profiles'] as Map<String, dynamic>? ?? {};
    final images = (map['image_urls'] as List?)?.cast<String>() ?? [];
    return Item(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      pricePerDay: (map['price_per_day'] as num?)?.toDouble() ?? 0,
      deposit: map['deposit'] != null ? (map['deposit'] as num).toDouble() : null,
      categoryId: map['category_id'] as String? ?? '',
      imageUrls: images.isNotEmpty
          ? images
          : ['https://images.unsplash.com/photo-1516724562728-afc824a36e84?w=800'],
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: map['review_count'] as int? ?? 0,
      ownerName: owner['name'] as String? ?? 'Пользователь',
      ownerAvatar: owner['avatar_url'] as String? ?? 'https://i.pravatar.cc/100',
      ownerTrustScore: owner['trust_score'] as int? ?? 50,
      district: map['district'] as String? ?? '',
      isAvailable: true,
    );
  }
}
