import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/product.dart';
import '../../providers/products_provider.dart';
import 'product_form_screen.dart';

class ProductsListScreen extends ConsumerStatefulWidget {
  const ProductsListScreen({super.key});

  @override
  ConsumerState<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends ConsumerState<ProductsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsRepositoryProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final lowStockCount = ref.watch(lowStockProductsProvider).length;
    final expiredCount = ref.watch(expiredProductsProvider).length;

    return ScaffoldPage.scrollable(
      header: PageHeader(
        title: const Text('إدارة المنتجات'),
        commandBar: Row(
          children: [
            FilledButton(
              child: const Row(
                children: [
                  Icon(FluentIcons.add, size: 16),
                  SizedBox(width: 8),
                  Text('إضافة منتج جديد'),
                ],
              ),
              onPressed: () => _showAddProduct(context),
            ),
            const SizedBox(width: 8),
            Button(
              child: const Row(
                children: [
                  Icon(FluentIcons.refresh, size: 16),
                  SizedBox(width: 8),
                  Text('تحديث'),
                ],
              ),
              onPressed: () {
                ref.invalidate(productsRepositoryProvider);
              },
            ),
          ],
        ),
      ),
      children: [
        // Alerts
        if (lowStockCount > 0 || expiredCount > 0)
          Padding(
            padding: const EdgeInsets.all(AppTheme.paddingMedium),
            child: Column(
              children: [
                if (lowStockCount > 0)
                  InfoBar(
                    title: Text(
                      '⚠️ تنبيه: $lowStockCount منتج قارب على النفاد',
                    ),
                    severity: InfoBarSeverity.warning,
                  ),
                if (expiredCount > 0) ...[
                  const SizedBox(height: 8),
                  InfoBar(
                    title: Text('🚫 تحذير: $expiredCount منتج منتهي الصلاحية'),
                    severity: InfoBarSeverity.error,
                  ),
                ],
              ],
            ),
          ),

        // Search Bar
        Padding(
          padding: const EdgeInsets.all(AppTheme.paddingMedium),
          child: TextBox(
            controller: _searchController,
            placeholder: 'ابحث عن منتج (الاسم، الباركود، الشركة...)',
            prefix: const Padding(
              padding: EdgeInsets.only(left: 8.0, right: 8.0),
              child: Icon(FluentIcons.search, size: 16),
            ),
            suffix: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(FluentIcons.clear, size: 14),
                    onPressed: () {
                      _searchController.clear();
                      ref
                          .read(productSearchQueryProvider.notifier)
                          .setQuery('');
                      setState(() {});
                    },
                  )
                : null,
            onChanged: (value) {
              ref.read(productSearchQueryProvider.notifier).setQuery(value);
              setState(() {});
            },
          ),
        ),

        // Products List
        productsAsync.when(
          data: (products) {
            if (filteredProducts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(AppTheme.paddingXLarge),
                child: Center(
                  child: Column(
                    children: [
                      Icon(FluentIcons.product, size: 64),
                      SizedBox(height: 16),
                      Text('لا توجد منتجات', style: TextStyle(fontSize: 18)),
                      SizedBox(height: 8),
                      Text(
                        '  ابدأ بإضافة منتج جديد',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إجمالي المنتجات: ${filteredProducts.length}',
                    style: AppTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  ...filteredProducts.map(
                    (product) => _ProductCard(
                      product: product,
                      onEdit: () => _showEditProduct(context, product),
                      onDelete: () => _deleteProduct(product),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(AppTheme.paddingXLarge),
              child: ProgressRing(),
            ),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.paddingXLarge),
              child: Text('خطأ: $error'),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddProduct(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ProductFormScreen(),
    );
  }

  void _showEditProduct(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => ProductFormScreen(product: product),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل أنت متأكد من حذف "${product.name}"؟'),
        actions: [
          Button(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('حذف'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      await ref
          .read(productsRepositoryProvider.notifier)
          .deleteProduct(product.id);
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isAlert =
        product.isLowStock || product.isExpired || product.isNearExpiry;
    final alertColor = product.isExpired
        ? AppTheme.dangerLight
        : product.isLowStock
        ? AppTheme.warningLight
        : AppTheme.accentLight;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingMedium),
      padding: const EdgeInsets.all(AppTheme.paddingMedium),
      decoration: BoxDecoration(
        color: FluentTheme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: isAlert
              ? alertColor
              : FluentTheme.of(context).resources.dividerStrokeColorDefault,
          width: isAlert ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Product Icon/Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: alertColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: Icon(FluentIcons.product, size: 32, color: alertColor),
          ),
          const SizedBox(width: AppTheme.paddingMedium),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (product.categoryName != null) ...[
                      Icon(FluentIcons.label, size: 12),
                      SizedBox(width: 4),
                      Text(product.categoryName!, style: AppTheme.bodySmall),
                      SizedBox(width: 12),
                    ],
                    if (product.barcode != null) ...[
                      Icon(FluentIcons.q_r_code, size: 12),
                      SizedBox(width: 4),
                      Text(
                        product.barcode!,
                        style: AppTheme.bodySmall.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _InfoChip(
                      icon: FluentIcons.package,
                      label: '${product.quantity} ${product.unit}',
                      color: product.isLowStock
                          ? AppTheme.warningLight
                          : AppTheme.successLight,
                    ),
                    const SizedBox(width: 8),
                    _InfoChip(
                      icon: FluentIcons.money,
                      label: '${product.sellingPrice} ج.م',
                      color: AppTheme.accentLight,
                    ),
                    if (product.expiryDate != null) ...[
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: FluentIcons.calendar,
                        label:
                            '${product.expiryDate!.year}/${product.expiryDate!.month}',
                        color: product.isExpired
                            ? AppTheme.dangerLight
                            : product.isNearExpiry
                            ? AppTheme.warningLight
                            : Colors.grey,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Column(
            children: [
              IconButton(
                icon: const Icon(FluentIcons.edit, size: 16),
                onPressed: onEdit,
              ),
              const SizedBox(height: 4),
              IconButton(
                icon: const Icon(FluentIcons.delete, size: 16),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}
