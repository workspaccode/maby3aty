import 'package:drift/drift.dart' hide Column;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:fluent_ui/fluent_ui.dart' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/datasources/local/database.dart' as db;
import '../../providers/auth_provider.dart';

class StockMovementsScreen extends ConsumerWidget {
  const StockMovementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final database = ref.watch(databaseProvider);

    return ScaffoldPage(
      header: const PageHeader(title: Text('حركة المخزون')),
      content: FutureBuilder<List<StockMovementWithDetails>>(
        future: _loadStockMovements(database),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: ProgressRing());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(FluentIcons.error, size: 48, color: ui.Colors.red),
                  const SizedBox(height: 16),
                  Text('حدث خطأ: ${snapshot.error}'),
                ],
              ),
            );
          }

          final movements = snapshot.data ?? [];

          if (movements.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(FluentIcons.product_variant, size: 64),
                  SizedBox(height: 16),
                  Text('لا توجد حركات مخزون'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppTheme.paddingMedium),
            itemCount: movements.length,
            itemBuilder: (context, index) {
              final movement = movements[index];
              return _MovementCard(movement: movement);
            },
          );
        },
      ),
    );
  }

  Future<List<StockMovementWithDetails>> _loadStockMovements(
    db.AppDatabase database,
  ) async {
    final query =
        database.select(database.stockMovements).join([
            leftOuterJoin(
              database.products,
              database.products.id.equalsExp(database.stockMovements.productId),
            ),
            leftOuterJoin(
              database.users,
              database.users.id.equalsExp(database.stockMovements.userId),
            ),
          ])
          ..orderBy([OrderingTerm.desc(database.stockMovements.createdAt)])
          ..limit(100);

    final results = await query.get();

    return results.map((row) {
      final movement = row.readTable(database.stockMovements);
      final product = row.readTableOrNull(database.products);
      final user = row.readTableOrNull(database.users);

      return StockMovementWithDetails(
        id: movement.id,
        productName: product?.name ?? 'غير معروف',
        movementType: movement.movementType,
        quantity: movement.quantity,
        previousQuantity: movement.previousQuantity,
        newQuantity: movement.newQuantity,
        reason: movement.reason,
        userName: user?.fullName,
        createdAt: movement.createdAt,
      );
    }).toList();
  }
}

class StockMovementWithDetails {
  final int id;
  final String productName;
  final String movementType;
  final double quantity;
  final double previousQuantity;
  final double newQuantity;
  final String? reason;
  final String? userName;
  final DateTime createdAt;

  StockMovementWithDetails({
    required this.id,
    required this.productName,
    required this.movementType,
    required this.quantity,
    required this.previousQuantity,
    required this.newQuantity,
    this.reason,
    this.userName,
    required this.createdAt,
  });
}

class _MovementCard extends StatelessWidget {
  final StockMovementWithDetails movement;

  const _MovementCard({required this.movement});

  @override
  Widget build(BuildContext context) {
    final isIncrease = movement.quantity > 0;
    final color = _getMovementColor(movement.movementType);

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingSmall),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(_getMovementIcon(movement.movementType), color: color),
        ),
        title: Text(
          movement.productName,
          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  _getMovementTypeLabel(movement.movementType),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Text(
                  '${isIncrease ? '+' : ''}${movement.quantity.toInt()}',
                  style: TextStyle(
                    color: isIncrease
                        ? AppTheme.successLight
                        : AppTheme.dangerLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${movement.previousQuantity.toInt()} ← ${movement.newQuantity.toInt()}',
              style: const TextStyle(fontSize: 12),
            ),
            if (movement.reason != null) ...[
              const SizedBox(height: 4),
              Text(
                movement.reason!,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              DateFormat('yyyy-MM-dd HH:mm').format(movement.createdAt),
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: movement.userName != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[20],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  movement.userName!,
                  style: const TextStyle(fontSize: 11),
                ),
              )
            : null,
      ),
    );
  }

  Color _getMovementColor(String type) {
    switch (type) {
      case 'sale':
        return AppTheme.dangerLight;
      case 'purchase':
        return AppTheme.successLight;
      case 'in':
        return AppTheme.successLight;
      case 'out':
        return AppTheme.dangerLight;
      case 'adjustment':
        return AppTheme.warningLight;
      default:
        return Colors.blue;
    }
  }

  IconData _getMovementIcon(String type) {
    switch (type) {
      case 'sale':
        return FluentIcons.shopping_cart;
      case 'purchase':
        return FluentIcons.add_to;
      case 'in':
        return FluentIcons.add_to;
      case 'out':
        return FluentIcons.remove;
      case 'adjustment':
        return FluentIcons.edit;
      default:
        return FluentIcons.product_variant;
    }
  }

  String _getMovementTypeLabel(String type) {
    switch (type) {
      case 'sale':
        return 'بيع';
      case 'purchase':
        return 'شراء';
      case 'in':
        return 'إدخال';
      case 'out':
        return 'إخراج';
      case 'adjustment':
        return 'تعديل';
      default:
        return type;
    }
  }
}
