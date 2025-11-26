// ignore_for_file: avoid_dynamic_calls

import 'package:drift/drift.dart';
import 'package:drift/drift.dart' as drift;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/database.dart' as db;
import '../../domain/entities/sale.dart';
import '../providers/auth_provider.dart';
import '../providers/products_provider.dart';

part 'sales_provider.g.dart';

// Sales Repository Provider
@riverpod
class SalesRepository extends _$SalesRepository {
  @override
  Future<List<Sale>> build() async {
    return await _loadSales();
  }

  Future<List<Sale>> _loadSales() async {
    final database = ref.read(databaseProvider);

    final query = database.select(database.sales).join([
      leftOuterJoin(
        database.customers,
        database.customers.id.equalsExp(database.sales.customerId),
      ),
      leftOuterJoin(
        database.users,
        database.users.id.equalsExp(database.sales.userId),
      ),
    ]);

    final results = await query.get();

    return results.map((row) {
      final sale = row.readTable(database.sales);
      final customer = row.readTableOrNull(database.customers);
      final user = row.readTableOrNull(database.users);

      return Sale(
        id: sale.id,
        customerId: sale.customerId,
        customerName: customer?.name,
        userId: sale.userId,
        userName: user?.username,
        totalAmount: sale.totalAmount,
        discount: sale.discount,
        finalAmount: sale.finalAmount,
        paymentMethod: sale.paymentMethod,
        createdAt: sale.createdAt,
        items: [], // Will be loaded separately if needed
      );
    }).toList();
  }

  /// Create a new sale with items and update inventory
  Future<Sale> createSale({
    required List<SaleItemInput> items,
    int? customerId,
    required double totalAmount,
    required double discount,
    required double finalAmount,
    required String paymentMethod,
  }) async {
    final database = ref.read(databaseProvider);
    final currentUser = ref.read(authProvider).value;

    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    // Start transaction
    return await database.transaction(() async {
      // 1. Create the sale
      final saleId = await database
          .into(database.sales)
          .insert(
            db.SalesCompanion.insert(
              customerId: customerId != null
                  ? drift.Value(customerId)
                  : const drift.Value.absent(),
              userId: currentUser.id,
              totalAmount: totalAmount,
              discount: drift.Value(discount),
              finalAmount: finalAmount,
              paymentMethod: paymentMethod,
              createdAt: drift.Value(DateTime.now()),
            ),
          );

      // 2. Create sale items and update inventory
      final saleItems = <SaleItem>[];
      for (final item in items) {
        // Insert sale item
        await database
            .into(database.saleItems)
            .insert(
              db.SaleItemsCompanion.insert(
                saleId: saleId,
                productId: item.productId,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                totalPrice: item.totalPrice,
              ),
            );

        // Update product quantity
        final product = await (database.select(
          database.products,
        )..where((p) => p.id.equals(item.productId))).getSingle();

        await (database.update(
          database.products,
        )..where((p) => p.id.equals(item.productId))).write(
          db.ProductsCompanion(
            quantity: drift.Value(product.quantity - item.quantity),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );

        // Track stock movement
        await database
            .into(database.stockMovements)
            .insert(
              db.StockMovementsCompanion.insert(
                productId: item.productId,
                movementType: 'sale',
                quantity: -item.quantity,
                reason: drift.Value('Sale #$saleId'),
                createdAt: drift.Value(DateTime.now()),
                previousQuantity: product.quantity,
                newQuantity: product.quantity - item.quantity,
              ),
            );

        saleItems.add(
          SaleItem(
            id: 0, // Will be set by database
            saleId: saleId,
            productId: item.productId,
            productName: item.productName,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            totalPrice: item.totalPrice,
          ),
        );
      }

      // Invalidate products provider to refresh inventory
      ref.invalidate(productsRepositoryProvider);

      return Sale(
        id: saleId,
        customerId: customerId,
        userId: currentUser.id,
        userName: currentUser.username,
        totalAmount: totalAmount,
        discount: discount,
        finalAmount: finalAmount,
        paymentMethod: paymentMethod,
        createdAt: DateTime.now(),
        items: saleItems,
      );
    });
  }

  /// Get sale details with items
  Future<Sale> getSaleDetails(int saleId) async {
    final database = ref.read(databaseProvider);

    // Get sale info
    final saleQuery = database.select(database.sales).join([
      leftOuterJoin(
        database.customers,
        database.customers.id.equalsExp(database.sales.customerId),
      ),
      leftOuterJoin(
        database.users,
        database.users.id.equalsExp(database.sales.userId),
      ),
    ])..where(database.sales.id.equals(saleId));

    final saleRow = await saleQuery.getSingle();
    final sale = saleRow.readTable(database.sales);
    final customer = saleRow.readTableOrNull(database.customers);
    final user = saleRow.readTableOrNull(database.users);

    // Get sale items
    final itemsQuery = database.select(database.saleItems).join([
      leftOuterJoin(
        database.products,
        database.products.id.equalsExp(database.saleItems.productId),
      ),
    ])..where(database.saleItems.saleId.equals(saleId));

    final itemsRows = await itemsQuery.get();

    final items = itemsRows.map((row) {
      final item = row.readTable(database.saleItems);
      final product = row.readTableOrNull(database.products);

      return SaleItem(
        id: item.id,
        saleId: item.saleId,
        productId: item.productId,
        productName: product?.name ?? 'Unknown',
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        totalPrice: item.totalPrice,
      );
    }).toList();

    return Sale(
      id: sale.id,
      customerId: sale.customerId,
      customerName: customer?.name,
      userId: sale.userId,
      userName: user?.username,
      totalAmount: sale.totalAmount,
      discount: sale.discount,
      finalAmount: sale.finalAmount,
      paymentMethod: sale.paymentMethod,
      createdAt: sale.createdAt,
      items: items,
    );
  }

  /// Get today's sales
  Future<List<Sale>> getTodaySales() async {
    final database = ref.read(databaseProvider);
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final query =
        database.select(database.sales).join([
            leftOuterJoin(
              database.customers,
              database.customers.id.equalsExp(database.sales.customerId),
            ),
            leftOuterJoin(
              database.users,
              database.users.id.equalsExp(database.sales.userId),
            ),
          ])
          ..where(database.sales.createdAt.isBiggerOrEqualValue(startOfDay))
          ..where(database.sales.createdAt.isSmallerThanValue(endOfDay));

    final results = await query.get();

    return results.map((row) {
      final sale = row.readTable(database.sales);
      final customer = row.readTableOrNull(database.customers);
      final user = row.readTableOrNull(database.users);

      return Sale(
        id: sale.id,
        customerId: sale.customerId,
        customerName: customer?.name,
        userId: sale.userId,
        userName: user?.username,
        totalAmount: sale.totalAmount,
        discount: sale.discount,
        finalAmount: sale.finalAmount,
        paymentMethod: sale.paymentMethod,
        createdAt: sale.createdAt,
        items: [],
      );
    }).toList();
  }
}

/// Input model for creating sale items
class SaleItemInput {
  final int productId;
  final String productName;
  final double quantity;
  final double unitPrice;
  final double totalPrice;

  SaleItemInput({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });
}
