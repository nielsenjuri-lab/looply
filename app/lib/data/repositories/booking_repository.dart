import '../../core/models.dart';

abstract class BookingRepository {
  Future<List<Booking>> getUserBookings();
  Future<Booking> getBookingById(String id);
  Future<Booking> createBooking({
    required Item item,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<void> confirmHandover(String bookingId);
  Future<void> confirmReturn(String bookingId);
  Future<void> cancelBooking(String bookingId);
}

class MockBookingRepository implements BookingRepository {
  final List<Booking> _bookings = [
    Booking(
      id: 'b1',
      item: kMockItems[0],
      startDate: DateTime.now().add(const Duration(days: 3)),
      endDate: DateTime.now().add(const Duration(days: 7)),
      status: BookingStatus.confirmed,
      totalAmount: 8000,
      depositAmount: null,
    ),
    Booking(
      id: 'b2',
      item: kMockItems[1],
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      endDate: DateTime.now().add(const Duration(days: 1)),
      status: BookingStatus.active,
      totalAmount: 10500,
      depositAmount: 10000,
    ),
  ];

  @override
  Future<List<Booking>> getUserBookings() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _bookings;
  }

  @override
  Future<Booking> getBookingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _bookings.firstWhere((b) => b.id == id);
  }

  @override
  Future<Booking> createBooking({
    required Item item,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final days = endDate.difference(startDate).inDays + 1;
    final booking = Booking(
      id: 'b${_bookings.length + 1}',
      item: item,
      startDate: startDate,
      endDate: endDate,
      status: BookingStatus.pending,
      totalAmount: days * item.pricePerDay,
      depositAmount: item.deposit,
    );
    _bookings.add(booking);
    return booking;
  }

  @override
  Future<void> confirmHandover(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> confirmReturn(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
