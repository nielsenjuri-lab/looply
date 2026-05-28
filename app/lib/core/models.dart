class ItemCategory {
  final String id;
  final String name;
  final String icon;

  const ItemCategory({required this.id, required this.name, required this.icon});
}

class Item {
  final String id;
  final String title;
  final String description;
  final double pricePerDay;
  final double? deposit;
  final String categoryId;
  final List<String> imageUrls;
  final double rating;
  final int reviewCount;
  final String ownerName;
  final String ownerAvatar;
  final int ownerTrustScore;
  final String district;
  final bool isAvailable;

  const Item({
    required this.id,
    required this.title,
    required this.description,
    required this.pricePerDay,
    this.deposit,
    required this.categoryId,
    required this.imageUrls,
    required this.rating,
    required this.reviewCount,
    required this.ownerName,
    required this.ownerAvatar,
    required this.ownerTrustScore,
    required this.district,
    required this.isAvailable,
  });
}

class Booking {
  final String id;
  final Item item;
  final DateTime startDate;
  final DateTime endDate;
  final BookingStatus status;
  final double totalAmount;
  final double? depositAmount;

  const Booking({
    required this.id,
    required this.item,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalAmount,
    this.depositAmount,
  });

  int get days => endDate.difference(startDate).inDays;
}

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  active,
  returning,
  completed,
  cancelled,
  disputed,
}

extension BookingStatusLabel on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending: return 'Запрос';
      case BookingStatus.confirmed: return 'Подтверждено';
      case BookingStatus.inProgress: return 'В процессе';
      case BookingStatus.active: return 'Активно';
      case BookingStatus.returning: return 'Возврат';
      case BookingStatus.completed: return 'Завершено';
      case BookingStatus.cancelled: return 'Отменено';
      case BookingStatus.disputed: return 'Спор';
    }
  }
}

const List<ItemCategory> kCategories = [
  ItemCategory(id: 'cameras', name: 'Камеры', icon: '📷'),
  ItemCategory(id: 'gaming', name: 'PS5', icon: '🎮'),
  ItemCategory(id: 'projectors', name: 'Проекторы', icon: '📽'),
  ItemCategory(id: 'drones', name: 'Дроны', icon: '🚁'),
  ItemCategory(id: 'dj', name: 'DJ оборудование', icon: '🎧'),
  ItemCategory(id: 'tools', name: 'Инструменты', icon: '🔧'),
  ItemCategory(id: 'bikes', name: 'Велосипеды', icon: '🚲'),
  ItemCategory(id: 'camping', name: 'Camping', icon: '⛺'),
];

const List<String> kDistricts = [
  'Все районы',
  'Центральный',
  'Василеостровский',
  'Петроградский',
  'Адмиралтейский',
  'Московский',
  'Выборгский',
  'Кировский',
  'Невский',
  'Приморский',
  'Красногвардейский',
];

final List<Item> kMockItems = [
  Item(
    id: '1',
    title: 'Sony A7S III',
    description: 'Профессиональная полнокадровая камера. Идеальна для съёмки в темноте и видео 4K.',
    pricePerDay: 2000,
    deposit: null,
    categoryId: 'cameras',
    imageUrls: ['https://images.unsplash.com/photo-1516724562728-afc824a36e84?w=800'],
    rating: 4.9,
    reviewCount: 128,
    ownerName: 'Александр',
    ownerAvatar: 'https://i.pravatar.cc/100?img=3',
    ownerTrustScore: 98,
    district: 'Василеостровский',
    isAvailable: true,
  ),
  Item(
    id: '2',
    title: 'DJ Pioneer XDJ-RX3',
    description: 'Автономная DJ-система с двумя деками. Профессиональный уровень.',
    pricePerDay: 3500,
    deposit: 10000,
    categoryId: 'dj',
    imageUrls: ['https://images.unsplash.com/photo-1571266752326-8f3b5b9e0c6b?w=800'],
    rating: 4.8,
    reviewCount: 74,
    ownerName: 'Дмитрий',
    ownerAvatar: 'https://i.pravatar.cc/100?img=8',
    ownerTrustScore: 94,
    district: 'Центральный',
    isAvailable: true,
  ),
  Item(
    id: '3',
    title: 'Sony PlayStation 5',
    description: 'PS5 с двумя джойстиками и 5 играми. Самовывоз.',
    pricePerDay: 1500,
    deposit: 5000,
    categoryId: 'gaming',
    imageUrls: ['https://images.unsplash.com/photo-1607853202273-797f1c22a38e?w=800'],
    rating: 4.7,
    reviewCount: 56,
    ownerName: 'Кирилл',
    ownerAvatar: 'https://i.pravatar.cc/100?img=12',
    ownerTrustScore: 87,
    district: 'Петроградский',
    isAvailable: true,
  ),
  Item(
    id: '4',
    title: 'Проектор Epson EH-TW7400',
    description: '4K проектор для домашнего кинотеатра или мероприятий. Яркость 2400 лм.',
    pricePerDay: 1800,
    deposit: 8000,
    categoryId: 'projectors',
    imageUrls: ['https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800'],
    rating: 4.6,
    reviewCount: 43,
    ownerName: 'Мария',
    ownerAvatar: 'https://i.pravatar.cc/100?img=5',
    ownerTrustScore: 91,
    district: 'Московский',
    isAvailable: true,
  ),
];
