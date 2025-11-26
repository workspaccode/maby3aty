import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/products_provider.dart';
import 'stock_movements_screen.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowStockProducts = ref.watch(lowStockProductsProvider);
    final expiredProducts = ref.watch(expiredProductsProvider);
    final nearExpiryProducts = ref.watch(nearExpiryProductsProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('إدارة المخزون'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.product_variant),
              label: const Text('حركة المخزون'),
              onPressed: () {
                Navigator.push(
                  context,
                  FluentPageRoute(
                    builder: (context) => const StockMovementsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alert Stats
            Wrap(
              spacing: AppTheme.paddingMedium,
              runSpacing: AppTheme.paddingMedium,
              children: [
                _AlertCard(
                  title: 'منتجات قاربت على النفاد',
                  count: lowStockProducts.length,
                  icon: FluentIcons.warning,
                  color: AppTheme.warningLight,
                ),
                _AlertCard(
                  title: 'منتجات منتهية الصلاحية',
                  count: expiredProducts.length,
                  icon: FluentIcons.error_badge,
                  color: AppTheme.dangerLight,
                ),
                _AlertCard(
                  title: 'تقارب انتهاء الصلاحية',
                  count: nearExpiryProducts.length,
                  icon: FluentIcons.clock,
                  color: AppTheme.accentLight,
                ),
              ],
            ),

            const SizedBox(height: AppTheme.paddingLarge),

            // Low Stock Alert
            if (lowStockProducts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FluentIcons.warning,
                            color: AppTheme.warningLight,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'منتجات قاربت على النفاد (${lowStockProducts.length})',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...lowStockProducts.map(
                        (product) => _InventoryItem(
                          product: product,
                          alertType: 'نفاد',
                          alertColor: AppTheme.warningLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.paddingMedium),
            ],

            // Expired Products Alert
            if (expiredProducts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FluentIcons.error_badge,
                            color: AppTheme.dangerLight,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'منتجات منتهية الصلاحية (${expiredProducts.length})',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...expiredProducts.map(
                        (product) => _InventoryItem(
                          product: product,
                          alertType: 'منتهية',
                          alertColor: AppTheme.dangerLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.paddingMedium),
            ],

            // Near Expiry Alert
            if (nearExpiryProducts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            FluentIcons.clock,
                            color: AppTheme.accentLight,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'تقارب انتهاء الصلاحية (${nearExpiryProducts.length})',
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...nearExpiryProducts.map(
                        (product) => _InventoryItem(
                          product: product,
                          alertType: 'قريبة',
                          alertColor: AppTheme.accentLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.paddingMedium),
            ],

            // No Alerts
            if (lowStockProducts.isEmpty &&
                expiredProducts.isEmpty &&
                nearExpiryProducts.isEmpty) ...[
              const SizedBox(height: AppTheme.paddingXLarge),
              Center(
                child: Column(
                  children: [
                    Icon(
                      FluentIcons.check_mark,
                      size: 64,
                      color: AppTheme.successLight,
                    ),
                    const SizedBox(height: 16),
                    Text('لا توجد تنبيهات', style: AppTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'جميع المنتجات في حالة جيدة',
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _AlertCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(AppTheme.paddingLarge),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 32),
              const Spacer(),
              Text(
                '$count',
                style: AppTheme.displayLarge.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _InventoryItem extends StatelessWidget {
  final dynamic product;
  final String alertType;
  final Color alertColor;

  const _InventoryItem({
    required this.product,
    required this.alertType,
    required this.alertColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: alertColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        color: alertColor.withOpacity(0.05),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الكمية المتوفرة: ${product.quantity.toInt()}',
                  style: AppTheme.bodySmall,
                ),
                if (product.expiryDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ الصلاحية: ${product.expiryDate!.toString().split(' ')[0]}',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: alertColor,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              alertType,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
