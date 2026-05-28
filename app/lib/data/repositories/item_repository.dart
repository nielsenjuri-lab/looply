import '../../core/models.dart';

abstract class ItemRepository {
  Future<List<Item>> getItems({String? categoryId, String? district});
  Future<Item> getItemById(String id);
  Future<List<Item>> getFeaturedItems();
  Future<List<Item>> searchItems(String query);
}

class MockItemRepository implements ItemRepository {
  @override
  Future<List<Item>> getItems({String? categoryId, String? district}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    var items = List<Item>.from(kMockItems);
    if (categoryId != null && categoryId.isNotEmpty) {
      items = items.where((i) => i.categoryId == categoryId).toList();
    }
    if (district != null && district.isNotEmpty && district != 'Все районы') {
      items = items.where((i) => i.district == district).toList();
    }
    return items;
  }

  @override
  Future<Item> getItemById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return kMockItems.firstWhere((i) => i.id == id);
  }

  @override
  Future<List<Item>> getFeaturedItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return kMockItems.where((i) => i.rating >= 4.7).toList();
  }

  @override
  Future<List<Item>> searchItems(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final q = query.toLowerCase();
    return kMockItems
        .where((i) =>
            i.title.toLowerCase().contains(q) ||
            i.description.toLowerCase().contains(q))
        .toList();
  }
}
