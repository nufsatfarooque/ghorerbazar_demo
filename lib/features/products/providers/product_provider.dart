import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';

/// Product service provider
final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService();
});

/// All products provider
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getProducts();
});

/// Filtered products provider
final filteredProductsProvider = FutureProvider.autoDispose.family<
    List<Product>, ProductFilter>((ref, filter) async {
  final productService = ref.watch(productServiceProvider);
  final products = await productService.getProducts(
    category: filter.category,
    searchQuery: filter.searchQuery,
    sortByPrice: filter.sortByPrice, // ✅ FIXED — no 'sortBy'
    ascending: filter.ascending,
  );
  return products;
});

/// Product by ID provider
final productByIdProvider =
    FutureProvider.family<Product?, String>((ref, productId) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getProductById(productId);
});

/// Categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getCategories();
});

/// Search query state provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Selected category state provider
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Sort option state provider — only price sorting
final sortOptionProvider =
    StateProvider<SortOption>((ref) => SortOption.priceLowToHigh);

/// Product filter model
class ProductFilter {
  final String? category;
  final String? searchQuery;
  final bool sortByPrice;
  final bool ascending;

  const ProductFilter({
    this.category,
    this.searchQuery,
    this.sortByPrice = false,
    this.ascending = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductFilter &&
          category == other.category &&
          searchQuery == other.searchQuery &&
          sortByPrice == other.sortByPrice &&
          ascending == other.ascending;

  @override
  int get hashCode =>
      category.hashCode ^
      searchQuery.hashCode ^
      sortByPrice.hashCode ^
      ascending.hashCode;
}

/// Sort options enum — only allow sorting by price
enum SortOption {
  priceLowToHigh('Price: Low to High', true),
  priceHighToLow('Price: High to Low', false);

  final String label;
  final bool ascending;

  const SortOption(this.label, this.ascending);
}
