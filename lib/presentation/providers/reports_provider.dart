import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/database.dart' as db;
import '../../domain/entities/sale.dart';
import '../providers/auth_provider.dart';

part 'reports_provider.g.dart';

// Reports Repository Provider
@riverpod
class ReportsRepository extends _$ReportsRepository {
  @override
  Future<ReportsData> build() async {
    return await _loadReportsData();
  }

  Future<ReportsData> _loadReportsData() async {
    final database = ref.read(databaseProvider);
    final now = DateTime.now();

    // Today's sales
    final todaySales = await _getSalesForPeriod(
      database,
      DateTime(now.year, now.month, now.day),
      now,
    );

    // This week's sales
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekSales = await _getSalesForPeriod(
      database,
      DateTime(weekStart.year, weekStart.month, weekStart.day),
      now,
    );

    // This month's sales
    final monthSales = await _getSalesForPeriod(
      database,
      DateTime(now.year, now.month, 1),
      now,
    );

    // This year's sales
    final yearSales = await _getSalesForPeriod(
      database,
      DateTime(now.year, 1, 1),
      now,
    );

    return ReportsData(
      todaySales: todaySales,
      weekSales: weekSales,
      monthSales: monthSales,
      yearSales: yearSales,
    );
  }

  Future<SalesPeriodData> _getSalesForPeriod(
    db.AppDatabase database,
    DateTime start,
    DateTime end,
  ) async {
    final query = database.select(database.sales)
      ..where((s) => s.createdAt.isBiggerOrEqualValue(start))
      ..where(
        (s) => s.createdAt.isSmallerThanValue(end.add(const Duration(days: 1))),
      );

    final sales = await query.get();

    final totalRevenue = sales.fold<double>(
      0,
      (sum, sale) => sum + sale.finalAmount,
    );

    final totalDiscount = sales.fold<double>(
      0,
      (sum, sale) => sum + sale.discount,
    );

    // Calculate profit (simplified - should include cost price)
    final totalProfit = totalRevenue * 0.3; // Assuming 30% profit margin

    return SalesPeriodData(
      totalSales: sales.length,
      totalRevenue: totalRevenue,
      totalDiscount: totalDiscount,
      totalProfit: totalProfit,
      sales: sales
          .map(
            (s) => Sale(
              id: s.id,
              customerId: s.customerId,
              userId: s.userId,
              totalAmount: s.totalAmount,
              discount: s.discount,
              finalAmount: s.finalAmount,
              paymentMethod: s.paymentMethod,
              createdAt: s.createdAt,
              items: [],
            ),
          )
          .toList(),
    );
  }

  /// Get sales for a custom date range
  Future<SalesPeriodData> getSalesForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final database = ref.read(databaseProvider);
    return await _getSalesForPeriod(database, start, end);
  }

  /// Get top selling products
  Future<List<TopProduct>> getTopProducts({int limit = 10}) async {
    final database = ref.read(databaseProvider);

    final query = database.select(database.saleItems).join([
      leftOuterJoin(
        database.products,
        database.products.id.equalsExp(database.saleItems.productId),
      ),
    ]);

    final results = await query.get();

    // Group by product and calculate totals
    final Map<int, TopProduct> productMap = {};

    for (final row in results) {
      final item = row.readTable(database.saleItems);
      final product = row.readTableOrNull(database.products);

      if (product != null) {
        if (productMap.containsKey(product.id)) {
          productMap[product.id] = TopProduct(
            productId: product.id,
            productName: product.name,
            totalQuantity:
                productMap[product.id]!.totalQuantity + item.quantity,
            totalRevenue:
                productMap[product.id]!.totalRevenue + item.totalPrice,
          );
        } else {
          productMap[product.id] = TopProduct(
            productId: product.id,
            productName: product.name,
            totalQuantity: item.quantity,
            totalRevenue: item.totalPrice,
          );
        }
      }
    }

    final topProducts = productMap.values.toList()
      ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

    return topProducts.take(limit).toList();
  }
}

// Data models
class ReportsData {
  final SalesPeriodData todaySales;
  final SalesPeriodData weekSales;
  final SalesPeriodData monthSales;
  final SalesPeriodData yearSales;

  ReportsData({
    required this.todaySales,
    required this.weekSales,
    required this.monthSales,
    required this.yearSales,
  });
}

class SalesPeriodData {
  final int totalSales;
  final double totalRevenue;
  final double totalDiscount;
  final double totalProfit;
  final List<Sale> sales;

  SalesPeriodData({
    required this.totalSales,
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalProfit,
    required this.sales,
  });
}

class TopProduct {
  final int productId;
  final String productName;
  final double totalQuantity;
  final double totalRevenue;

  TopProduct({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenue,
  });
}
