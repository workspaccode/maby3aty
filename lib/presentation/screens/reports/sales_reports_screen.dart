import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/reports_provider.dart';
import '../../widgets/report_action_bar.dart';

class SalesReportsScreen extends ConsumerWidget {
  const SalesReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(reportsRepositoryProvider);

    return ScaffoldPage(
      header: const PageHeader(title: Text('تقارير المبيعات')),
      content: reportsAsync.when(
        data: (reports) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Modern Action Buttons
              ReportActionBar(
                onPrint: () {
                  // TODO: Implement print functionality
                },
              ),

              const SizedBox(height: AppTheme.paddingLarge),

              // Summary Cards
              Wrap(
                spacing: AppTheme.paddingMedium,
                runSpacing: AppTheme.paddingMedium,
                children: [
                  _SalesCard(
                    title: 'مبيعات اليوم',
                    data: reports.todaySales,
                    color: AppTheme.primaryLight,
                  ),
                  _SalesCard(
                    title: 'مبيعات الأسبوع',
                    data: reports.weekSales,
                    color: AppTheme.accentLight,
                  ),
                  _SalesCard(
                    title: 'مبيعات الشهر',
                    data: reports.monthSales,
                    color: AppTheme.successLight,
                  ),
                  _SalesCard(
                    title: 'مبيعات السنة',
                    data: reports.yearSales,
                    color: AppTheme.warningLight,
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.paddingLarge),

              // Top Products Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المنتجات الأكثر مبيعاً',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppTheme.paddingMedium),
                      FutureBuilder<List<TopProduct>>(
                        future: ref
                            .read(reportsRepositoryProvider.notifier)
                            .getTopProducts(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(child: ProgressRing());
                          }

                          if (snapshot.hasError) {
                            return Text('خطأ: ${snapshot.error}');
                          }

                          final products = snapshot.data ?? [];

                          if (products.isEmpty) {
                            return const Text('لا توجد بيانات');
                          }

                          return Column(
                            children: products.map((product) {
                              return ListTile(
                                title: Text(product.productName),
                                subtitle: Text(
                                  'الكمية المباعة: ${product.totalQuantity.toInt()}',
                                ),
                                trailing: Text(
                                  '${product.totalRevenue.toStringAsFixed(2)} ج.م',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.successLight,
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: ProgressRing()),
        error: (error, stack) => Center(child: Text('حدث خطأ: $error')),
      ),
    );
  }
}

class _SalesCard extends StatelessWidget {
  final String title;
  final SalesPeriodData data;
  final Color color;

  const _SalesCard({
    required this.title,
    required this.data,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(AppTheme.paddingLarge),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.titleMedium.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatRow('عدد المبيعات', '${data.totalSales}'),
          const SizedBox(height: 8),
          _buildStatRow(
            'إجمالي الإيرادات',
            '${data.totalRevenue.toStringAsFixed(2)} ج.م',
          ),
          const SizedBox(height: 8),
          _buildStatRow(
            'الخصومات',
            '${data.totalDiscount.toStringAsFixed(2)} ج.م',
          ),
          const SizedBox(height: 8),
          _buildStatRow(
            'الربح المتوقع',
            '${data.totalProfit.toStringAsFixed(2)} ج.م',
            valueColor: AppTheme.successLight,
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
