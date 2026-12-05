import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._client);

  final SupabaseClient _client;

  Future<List<Category>> fetchAll() async {
    final rows = await _client
        .from('categories')
        .select()
        .order('sort_order', ascending: true)
        .order('name', ascending: true);
    return rows.map(Category.fromMap).toList();
  }

  Future<Category> create({
    required String name,
    required String type,
    required String icon,
    required String color,
    int sortOrder = 0,
  }) async {
    final row = await _client
        .from('categories')
        .insert({
          'name': name.trim(),
          'type': type,
          'icon': icon,
          'color': color,
          'sort_order': sortOrder,
        })
        .select()
        .single();
    return Category.fromMap(row);
  }

  Future<void> update(Category category) async {
    await _client
        .from('categories')
        .update(category.toInsertMap())
        .eq('id', category.id);
  }

  Future<void> setArchived(String id, bool archived) async {
    await _client
        .from('categories')
        .update({'is_archived': archived})
        .eq('id', id);
  }
}
