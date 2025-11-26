import 'package:drift/drift.dart' as drift;
import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/database.dart' as db;
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import 'auth_provider.dart';

part 'products_provider.g.dart';

// Products Repository Provider
@riverpod
class ProductsRepository extends _$ProductsRepository {
  @override
  Future<List<Product>> build() async {
    return await _loadProducts();
  }

  Future<List<Product>> _loadProducts() async {
    final database = ref.read(databaseProvider);

    final query = database.select(database.products).join([
      leftOuterJoin(
        database.categories,
        database.categories.id.equalsExp(database.products.categoryId),
      ),
    ]);

    final results = await query.get();

    return results.map((row) {
      final product = row.readTable(database.products);
      final category = row.readTableOrNull(database.categories);

      return Product(
        id: product.id,
        name: product.name,
        barcode: product.barcode,
        description: product.description,
        categoryId: product.categoryId,
        categoryName: category?.name,
        manufacturer: product.manufacturer,
        purchasePrice: product.purchasePrice,
        sellingPrice: product.sellingPrice,
        quantity: product.quantity,
        reorderLevel: product.reorderLevel,
        expiryDate: product.expiryDate,
        imagePath: product.imagePath,
        unit: product.unit,
        isActive: product.isActive,
        createdAt: product.createdAt,
        updatedAt: product.updatedAt,
      );
    }).toList();
  }

  Future<void> addProduct({
    required String name,
    String? barcode,
    String? description,
    int? categoryId,
    String? manufacturer,
    required double purchasePrice,
    required double sellingPrice,
    double quantity = 0,
    double reorderLevel = 10,
    DateTime? expiryDate,
    String? imagePath,
    String unit = 'قطعة',
  }) async {
    final database = ref.read(databaseProvider);

    await database
        .into(database.products)
        .insert(
          db.ProductsCompanion.insert(
            name: name,
            barcode: drift.Value(barcode),
            description: drift.Value(description),
            categoryId: drift.Value(categoryId),
            manufacturer: drift.Value(manufacturer),
            purchasePrice: purchasePrice,
            sellingPrice: sellingPrice,
            quantity: drift.Value(quantity),
            reorderLevel: drift.Value(reorderLevel),
            expiryDate: drift.Value(expiryDate),
            imagePath: drift.Value(imagePath),
            unit: drift.Value(unit),
          ),
        );

    // Refresh the list
    state = await AsyncValue.guard(() => _loadProducts());
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    String? barcode,
    String? description,
    int? categoryId,
    String? manufacturer,
    required double purchasePrice,
    required double sellingPrice,
    required double quantity,
    double reorderLevel = 10,
    DateTime? expiryDate,
    String? imagePath,
    String unit = 'قطعة',
    bool isActive = true,
  }) async {
    final database = ref.read(databaseProvider);

    await (database.update(
      database.products,
    )..where((p) => p.id.equals(id))).write(
      db.ProductsCompanion(
        name: drift.Value(name),
        barcode: drift.Value(barcode),
        description: drift.Value(description),
        categoryId: drift.Value(categoryId),
        manufacturer: drift.Value(manufacturer),
        purchasePrice: drift.Value(purchasePrice),
        sellingPrice: drift.Value(sellingPrice),
        quantity: drift.Value(quantity),
        reorderLevel: drift.Value(reorderLevel),
        expiryDate: drift.Value(expiryDate),
        imagePath: drift.Value(imagePath),
        unit: drift.Value(unit),
        isActive: drift.Value(isActive),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );

    // Refresh the list
    state = await AsyncValue.guard(() => _loadProducts());
  }

  Future<void> deleteProduct(int id) async {
    final database = ref.read(databaseProvider);

    await (database.delete(
      database.products,
    )..where((p) => p.id.equals(id))).go();

    // Refresh the list
    state = await AsyncValue.guard(() => _loadProducts());
  }

  Future<Product?> getProduct(int id) async {
    final products = state.value ?? [];
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

// Categories Provider
@riverpod
class CategoriesRepository extends _$CategoriesRepository {
  @override
  Future<List<Category>> build() async {
    return await _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    final database = ref.read(databaseProvider);

    final categories = await database.select(database.categories).get();

    return categories.map((cat) {
      return Category(
        id: cat.id,
        name: cat.name,
        description: cat.description,
        createdAt: cat.createdAt,
      );
    }).toList();
  }

  Future<void> addCategory(String name, {String? description}) async {
    final database = ref.read(databaseProvider);

    await database
        .into(database.categories)
        .insert(
          db.CategoriesCompanion.insert(
            name: name,
            description: drift.Value(description),
          ),
        );

    state = await AsyncValue.guard(() => _loadCategories());
  }
}

// Search Query Provider
@riverpod
class ProductSearchQuery extends _$ProductSearchQuery {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

// Filtered Products Provider
@riverpod
List<Product> filteredProducts(Ref ref) {
  final products = ref.watch(productsRepositoryProvider).value ?? [];
  final searchQuery = ref.watch(productSearchQueryProvider).toLowerCase();

  if (searchQuery.isEmpty) {
    return products;
  }

  return products.where((product) {
    return product.name.toLowerCase().contains(searchQuery) ||
        (product.barcode?.toLowerCase().contains(searchQuery) ?? false) ||
        (product.manufacturer?.toLowerCase().contains(searchQuery) ?? false) ||
        (product.categoryName?.toLowerCase().contains(searchQuery) ?? false);
  }).toList();
}

// Low Stock Products Provider
@riverpod
List<Product> lowStockProducts(Ref ref) {
  final products = ref.watch(productsRepositoryProvider).value ?? [];
  return products.where((p) => p.isLowStock && p.isActive).toList();
}

// Expired Products Provider
@riverpod
List<Product> expiredProducts(Ref ref) {
  final products = ref.watch(productsRepositoryProvider).value ?? [];
  return products.where((p) => p.isExpired && p.isActive).toList();
}

// Near Expiry Products Provider
@riverpod
List<Product> nearExpiryProducts(Ref ref) {
  final products = ref.watch(productsRepositoryProvider).value ?? [];
  return products.where((p) => p.isNearExpiry && p.isActive).toList();
}
