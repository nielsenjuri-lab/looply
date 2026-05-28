import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models.dart';
import 'item_repository.dart';

class SupabaseItemRepository implements ItemRepository {
  final _client = Supabase.instance.client;

  @override
  Future<List<Item>> getItems({String? categoryId, String? district}) async {
    var query = _client
        .from('items')
        .select('*, profiles!owner_id(name, avatar_url, trust_score, rating, review_count)')
        .eq('status', 'published');

    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.eq('category_id', categoryId);
    }
    if (district != null && district.isNotEmpty && district != 'Все районы') {
      query = query.eq('district', district);
    }

    final data = await query.order('created_at', ascending: false);
    return (data as List).map((e) => _fromMap(e)).toList();
  }

  @override
  Future<Item> getItemById(String id) async {
    final data = await _client
        .from('items')
        .select('*, profiles!owner_id(name, avatar_url, trust_score, rating, review_count)')
        .eq('id', id)
        .single();
    return _fromMap(data);
  }

  @override
  Future<List<Item>> getFeaturedItems() async {
    final data = await _client
        .from('items')
        .select('*, profiles!owner_id(name, avatar_url, trust_score, rating, review_count)')
        .eq('status', 'published')
        .gte('rating', 4.5)
        .order('rating', ascending: false)
        .limit(10);
    return (data as List).map((e) => _fromMap(e)).toList();
  }

  @override
  Future<List<Item>> searchItems(String query) async {
    final data = await _client
        .from('items')
        .select('*, profiles!owner_id(name, avatar_url, trust_score, rating, review_count)')
        .eq('status', 'published')
        .or('title.ilike.%$query%,description.ilike.%$query%');
    return (data as List).map((e) => _fromMap(e)).toList();
  }

  Item _fromMap(Map<String, dynamic> map) {
    final owner = map['profiles'] as Map<String, dynamic>? ?? {};
    final images = (map['image_urls'] as List?)?.cast<String>() ?? [];

    return Item(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      pricePerDay: (map['price_per_day'] as num).toDouble(),
      deposit: map['deposit'] != null ? (map['deposit'] as num).toDouble() : null,
      categoryId: map['category_id'] as String,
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
