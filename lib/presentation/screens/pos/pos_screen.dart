import 'dart:io';

import 'package:fluent_ui/fluent_ui.dart' as ui;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/sale.dart';
import '../../providers/pos_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/sales_provider.dart';

class POSScreen extends ConsumerStatefulWidget {
  const POSScreen({super.key});

  @override
  ConsumerState<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends ConsumerState<POSScreen> {
  final _searchController = TextEditingController();
  final _barcodeController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(posCartProvider);
    final products = ref.watch(filteredProductsProvider);
    final paymentMethod = ref.watch(selectedPaymentMethodProvider);

    return ScaffoldPage(
      padding: ui.EdgeInsets.zero,
      content: ui.Row(
        children: [
          // Left: Products List
          Expanded(
            flex: 3,
            child: ui.Container(
              color: FluentTheme.of(context).scaffoldBackgroundColor,
              child: ui.Column(
                children: [
                  // Search Bar
                  ui.Container(
                    padding: const ui.EdgeInsets.all(AppTheme.paddingMedium),
                    decoration: BoxDecoration(
                      color: FluentTheme.of(context).cardColor,
                      border: Border(
                        bottom: BorderSide(
                          color: FluentTheme.of(
                            context,
                          ).resources.dividerStrokeColorDefault,
                        ),
                      ),
                    ),
                    child: ui.Column(
                      children: [
                        ui.TextBox(
                          controller: _searchController,
                          placeholder: 'ابحث عن منتج بالاسم أو الباركود...',
                          prefix: const ui.Padding(
                            padding: EdgeInsets.only(left: 8, right: 8),
                            child: Icon(FluentIcons.search, size: 16),
                          ),
                          decoration: WidgetStatePropertyAll(
                            BoxDecoration(
                              color: FluentTheme.of(context).cardColor,
                              border: Border(
                                bottom: BorderSide(
                                  color: FluentTheme.of(
                                    context,
                                  ).resources.dividerStrokeColorDefault,
                                ),
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            ref
                                .read(productSearchQueryProvider.notifier)
                                .setQuery(value);
                          },
                        ),
                        const SizedBox(height: 8),
                        ui.TextBox(
                          controller: _barcodeController,
                          placeholder: 'أو امسح الباركود هنا...',
                          prefix: const ui.Padding(
                            padding: EdgeInsets.only(left: 8, right: 8),
                            child: Icon(FluentIcons.q_r_code, size: 16),
                          ),
                          onSubmitted: (barcode) {
                            _addProductByBarcode(barcode);
                            _barcodeController.clear();
                          },
                        ),
                      ],
                    ),
                  ),

                  // Products Grid
                  Expanded(
                    child: products.isEmpty
                        ? const Center(child: Text('لا توجد منتجات'))
                        : GridView.builder(
                            padding: const EdgeInsets.all(
                              AppTheme.paddingMedium,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 0.8,
                                  crossAxisSpacing: AppTheme.paddingMedium,
                                  mainAxisSpacing: AppTheme.paddingMedium,
                                ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final product = products[index];
                              return _ProductCard(
                                product: product,
                                onTap: () {
                                  ref
                                      .read(posCartProvider.notifier)
                                      .addProduct(product);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),

          // Right: Cart & Checkout
          Container(
            width: 400,
            decoration: BoxDecoration(
              color: FluentTheme.of(context).cardColor,
              border: Border(
                left: BorderSide(
                  color: FluentTheme.of(
                    context,
                  ).resources.dividerStrokeColorDefault,
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                // Cart Header
                Container(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: FluentTheme.of(
                          context,
                        ).resources.dividerStrokeColorDefault,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('سلة المشتريات', style: AppTheme.titleLarge),
                      if (cart.isNotEmpty)
                        ui.IconButton(
                          icon: const Icon(FluentIcons.delete, size: 16),
                          onPressed: () {
                            ref.read(posCartProvider.notifier).clear();
                          },
                        ),
                    ],
                  ),
                ),

                // Cart Items
                Expanded(
                  child: cart.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(FluentIcons.shopping_cart, size: 64),
                              SizedBox(height: 16),
                              Text('السلة فارغة'),
                              SizedBox(height: 8),
                              Text(
                                'اضغط على المنتج لإضافته',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppTheme.paddingMedium),
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final item = cart[index];
                            return _CartItemCard(item: item);
                          },
                        ),
                ),

                // Payment Method
                Container(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: FluentTheme.of(
                          context,
                        ).resources.dividerStrokeColorDefault,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('طريقة الدفع:'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RadioButton(
                              checked: paymentMethod == PaymentMethod.cash,
                              onChanged: (_) {
                                ref
                                    .read(
                                      selectedPaymentMethodProvider.notifier,
                                    )
                                    .setMethod(PaymentMethod.cash);
                              },
                              content: const Text('نقدي'),
                            ),
                          ),
                          Expanded(
                            child: RadioButton(
                              checked: paymentMethod == PaymentMethod.card,
                              onChanged: (_) {
                                ref
                                    .read(
                                      selectedPaymentMethodProvider.notifier,
                                    )
                                    .setMethod(PaymentMethod.card);
                              },
                              content: const Text('بطاقة'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Totals & Checkout
                Container(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  decoration: BoxDecoration(
                    color: FluentTheme.of(context).micaBackgroundColor,
                    border: Border(
                      top: BorderSide(
                        color: FluentTheme.of(
                          context,
                        ).resources.dividerStrokeColorDefault,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      _TotalRow(
                        label: 'المجموع الفرعي:',
                        value: ref.read(posCartProvider.notifier).subtotal,
                      ),
                      if (ref.read(posCartProvider.notifier).totalDiscount > 0)
                        _TotalRow(
                          label: 'الخصم:',
                          value: -ref
                              .read(posCartProvider.notifier)
                              .totalDiscount,
                          color: AppTheme.successLight,
                        ),
                      const ui.Divider(),
                      _TotalRow(
                        label: 'الإجمالي:',
                        value: ref.read(posCartProvider.notifier).total,
                        isTotal: true,
                      ),
                      const SizedBox(height: 16),
                      ui.FilledButton(
                        onPressed: cart.isEmpty
                            ? null
                            : () => _checkout(context),
                        child: const SizedBox(
                          width: double.infinity,
                          child: Center(child: Text('إتمام البيع')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addProductByBarcode(String barcode) {
    final products = ref.read(productsRepositoryProvider).value ?? [];
    Product? product;
    try {
      product = products.firstWhere((p) => p.barcode == barcode);
    } catch (e) {
      product = null;
    }

    if (product != null) {
      ref.read(posCartProvider.notifier).addProduct(product);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('المنتج غير موجود')));
    }
  }

  Future<void> _checkout(BuildContext context) async {
    try {
      final cart = ref.read(posCartProvider);
      final paymentMethod = ref.read(selectedPaymentMethodProvider);
      final cartNotifier = ref.read(posCartProvider.notifier);

      if (cart.isEmpty) return;

      // Show loading
      final loadingDialog = ui.showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const ContentDialog(
          title: Text('جاري حفظ البيع...'),
          content: Center(
            child: SizedBox(width: 50, height: 50, child: ProgressRing()),
          ),
        ),
      );

      // Prepare sale items
      final saleItems = cart.map((item) {
        return SaleItemInput(
          productId: item.product.id,
          productName: item.product.name,
          quantity: item.quantity,
          unitPrice: item.product.sellingPrice,
          totalPrice: item.total,
        );
      }).toList();

      // Create sale
      final sale = await ref
          .read(salesRepositoryProvider.notifier)
          .createSale(
            items: saleItems,
            totalAmount: cartNotifier.subtotal,
            discount: cartNotifier.totalDiscount,
            finalAmount: cartNotifier.total,
            paymentMethod: paymentMethod == PaymentMethod.cash
                ? 'cash'
                : 'card',
          );

      // Generate PDF
      File? pdfFile;
      try {
        pdfFile = await PdfGenerator.generateInvoice(sale);
      } catch (e) {
        // PDF generation failed but sale succeeded
        debugPrint('PDF generation failed: $e');
      }

      // Close loading dialog
      Navigator.pop(context);

      // Show success dialog
      if (!context.mounted) return;

      await ui.showDialog(
        context: context,
        builder: (dialogContext) => ContentDialog(
          title: const Text('تم إتمام البيع بنجاح ✅'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'رقم الفاتورة: #${sale.id}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'الإجمالي: ${NumberFormat.currency(symbol: 'ج.م').format(sale.finalAmount)}',
              ),
              const SizedBox(height: 4),
              Text('عدد المنتجات: ${sale.items.length}'),
              if (pdfFile != null) ...[
                const SizedBox(height: 8),
                Text(
                  'تم حفظ الفاتورة في: ${pdfFile.path}',
                  style: const TextStyle(fontSize: 10, color: ui.Colors.grey),
                ),
              ],
            ],
          ),
          actions: [
            if (pdfFile != null)
              Button(
                child: const Text('فتح PDF'),
                onPressed: () async {
                  try {
                    // Open PDF file with default app
                    await Process.run('cmd', ['/c', 'start', '', pdfFile!.path]);
                  } catch (e) {
                    debugPrint('Error opening PDF: $e');
                  }
                },
              ),
            ui.FilledButton(
              child: const Text('إغلاق'),
              onPressed: () {
                Navigator.pop(dialogContext);
                // Clear cart after successful sale
                ref.read(posCartProvider.notifier).clear();
              },
            ),
          ],
        ),
      );
    } catch (e) {
      // Close loading if it's open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      // Show error dialog
      if (!context.mounted) return;

      await ui.showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: const Text('حدث خطأ'),
          content: Text('فشل حفظ البيع: $e'),
          actions: [
            ui.FilledButton(
              child: const Text('إغلاق'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Button(
      onPressed: product.quantity > 0 ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.paddingSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Icon
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              ),
              child: Icon(
                FluentIcons.product,
                size: 40,
                color: AppTheme.primaryLight,
              ),
            ),
            const SizedBox(height: 8),

            // Product Name
            Text(
              product.name,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),

            // Price & Stock
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${product.sellingPrice} ج.م',
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.accentLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${product.quantity.toInt()}',
                  style: TextStyle(
                    fontSize: 12,
                    color: product.isLowStock
                        ? AppTheme.warningLight
                        : ui.Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends ConsumerWidget {
  final CartItem item;

  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingSmall),
      padding: const EdgeInsets.all(AppTheme.paddingSmall),
      decoration: BoxDecoration(
        border: Border.all(
          color: FluentTheme.of(context).resources.dividerStrokeColorDefault,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.product.name,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ui.IconButton(
                icon: const Icon(FluentIcons.delete, size: 14),
                onPressed: () {
                  ref
                      .read(posCartProvider.notifier)
                      .removeProduct(item.product.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              // Quantity Controls
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: FluentTheme.of(
                      context,
                    ).resources.dividerStrokeColorDefault,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ui.IconButton(
                      icon: const Icon(FluentIcons.remove, size: 12),
                      onPressed: () {
                        ref
                            .read(posCartProvider.notifier)
                            .updateQuantity(item.product.id, item.quantity - 1);
                      },
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('${item.quantity}'),
                    ),
                    ui.IconButton(
                      icon: const Icon(FluentIcons.add, size: 12),
                      onPressed: () {
                        ref
                            .read(posCartProvider.notifier)
                            .updateQuantity(item.product.id, item.quantity + 1);
                      },
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Price
              Text(
                '${item.product.sellingPrice} ج.م',
                style: AppTheme.bodySmall,
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('المجموع:', style: AppTheme.bodySmall),
              Text(
                '${item.total.toStringAsFixed(2)} ج.م',
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  final bool isTotal;

  const _TotalRow({
    required this.label,
    required this.value,
    this.color,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? AppTheme.titleLarge.copyWith(fontWeight: FontWeight.bold)
                : AppTheme.bodyMedium,
          ),
          Text(
            NumberFormat.currency(symbol: 'ج.م').format(value),
            style: isTotal
                ? AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentLight,
                  )
                : AppTheme.bodyMedium.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
