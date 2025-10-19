import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';
import '../../../core/local_storage_service.dart';

/// Product service handling all product operations
class ProductService {
  final _supabase = Supabase.instance.client;
  final _localStorage = LocalStorageService.instance;

  /// Get all products with optional filters
  Future<List<Product>> getProducts({
    String? category,
    String? searchQuery,
    bool sortByPrice = false,
    bool ascending = true, String? sortBy,
  }) async {
    try {
      print('Fetching products from Supabase...');
      dynamic query = _supabase.from('products').select();

      // Apply filters
      if (category != null && category.isNotEmpty) {
        print('Filtering by category: $category');
        query = query.eq('category', category);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        print('Searching for: $searchQuery');
        query = query.ilike('name', '%$searchQuery%');
      }

      // Apply sorting only by price
      if (sortByPrice) {
        print('Sorting by price (ascending: $ascending)');
        query = query.order('price', ascending: ascending);
      }

      final response = await query;
      print('Response from Supabase: $response');

      if (response == null) {
        print('Response is null, trying cache...');
        return await _getCachedProducts();
      }

      final products = (response as List)
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();

      print('Fetched ${products.length} products');

      // Cache products
      await _cacheProducts(products);

      return products;
    } catch (e, stackTrace) {
      print('Error fetching products: $e');
      print('Stack trace: $stackTrace');
      // Try to get cached products if network fails
      return await _getCachedProducts();
    }
  }

  /// Get product by ID
  Future<Product?> getProductById(String id) async {
    try {
      print('Fetching product by ID: $id');
      final response = await _supabase
          .from('products')
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        print('Product not found');
        return null;
      }

      print('Product found: ${response['name']}');
      return Product.fromJson(response);
    } catch (e) {
      print('Error fetching product by ID: $e');
      return null;
    }
  }

  /// Get distinct categories
  Future<List<String>> getCategories() async {
    try {
      print('Fetching categories...');
      final response = await _supabase
          .from('products')
          .select('category')
          .not('category', 'is', null);

      final categories = (response as List)
          .map((item) => item['category'] as String)
          .toSet()
          .toList();

      categories.sort();
      print('Found ${categories.length} categories: $categories');
      return categories;
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  /// Cache products locally
  Future<void> _cacheProducts(List<Product> products) async {
    try {
      final productMaps = products.map((p) => p.toJson()).toList();
      await _localStorage.saveList(
        LocalStorageService.productsStore,
        productMaps,
      );
      print('Products cached successfully');
    } catch (e) {
      print('Error caching products: $e');
    }
  }

  /// Get cached products
  Future<List<Product>> _getCachedProducts() async {
    try {
      print('Getting cached products...');
      final cached = await _localStorage.getList(
        LocalStorageService.productsStore,
      );
      final products = cached.map((json) => Product.fromJson(json)).toList();
      print('Found ${products.length} cached products');
      return products;
    } catch (e) {
      print('Error getting cached products: $e');
      return [];
    }
  }

  /// Search products
  Future<List<Product>> searchProducts(String query) async {
    return await getProducts(searchQuery: query);
  }

  /// Filter products by category
  Future<List<Product>> filterByCategory(String category) async {
    return await getProducts(category: category);
  }

  /// Sort products by price only
  Future<List<Product>> sortByPrice({
    bool ascending = true,
  }) async {
    return await getProducts(sortByPrice: true, ascending: ascending);
  }
}
