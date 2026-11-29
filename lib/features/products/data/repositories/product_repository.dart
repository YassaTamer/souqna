import 'dart:io';
import 'package:souqna/features/products/data/models/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductRepository {
  final _client = Supabase.instance.client;
  Future<List<ProductModel>> getProducts() async {
    final response = await _client
        .from('products')
        .select()
        .order('status', ascending: true)
        .order('created_at', ascending: false);

    return response.map((json) => ProductModel.fromJson(json)).toList();
  }

  Future<List<ProductModel>> getMyProducts() async {
    final user = _client.auth.currentUser;
    final response = await _client
        .from('products')
        .select()
        .eq('seller_id', user!.id)
        .order('created_at', ascending: false);
    return response.map((json) => ProductModel.fromJson(json)).toList();
  }

  Future<String> uploadImage(File file) async {
    final userId = _client.auth.currentUser!.id;
    final ext = file.path.split('.').last;
    final fileName = '${DateTime.now().microsecondsSinceEpoch}.$ext';
    final path = '$userId/$fileName';
    await _client.storage.from('product-images').upload(path, file);
    return _client.storage.from('product-images').getPublicUrl(path);
  }

  Future<void> createProduct({
    required String title,
    String? description,
    required double price,
    String? category,
    required List<String> images,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final productData = {
      'seller_id': userId,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'images': images,
    };
    await _client.from('products').insert(productData);
  }

  Future<void> updateProduct({
    required String id,
    required String title,
    String? description,
    required double price,
    String? category,
    required List<String> images,
  }) async {
    final productData = {
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'images': images,
    };

    final updated = await _client
        .from('products')
        .update(productData)
        .eq('id', id)
        .select();
    if (updated.isEmpty) {
      throw Exception('Product not found');
    }
  }

  Future<void> deleteProduct(String id) async {
    final deleted = await _client
        .from('products')
        .delete()
        .eq('id', id)
        .select();
    if (deleted.isEmpty) {
      throw Exception('Product not found');
    }
  }
}
