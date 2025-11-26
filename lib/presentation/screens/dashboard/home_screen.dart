import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmacy_pos/presentation/screens/customers/customers_screen.dart';
import 'package:pharmacy_pos/presentation/screens/inventory/inventory_screen.dart';
import 'package:pharmacy_pos/presentation/screens/pos/pos_screen.dart';
import 'package:pharmacy_pos/presentation/screens/products/products_list_screen.dart';
import 'package:pharmacy_pos/presentation/screens/reports/reports_screen.dart';
import 'package:pharmacy_pos/presentation/screens/settings/settings_screen.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/modern_title_bar.dart';
import '../../../domain/entities/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/products_provider.dart';
import '../../providers/reports_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final themeMode = ref.watch(themeModeProvider);

    return Column(
      children: [
        // Modern Custom Title Bar
        ModernTitleBar(
          title: 'نظام إدارة الصيدلية - مبيعاتي',
          actions: [
            Tooltip(
              message: 'تبديل الوضع',
              child: IconButton(
                icon: Icon(
                  themeMode == ThemeMode.light
                      ? FluentIcons.sunny
                      : themeMode == ThemeMode.dark
                      ? FluentIcons.clear_night
                      : FluentIcons.brightness,
                  size: 16,
                ),
                onPressed: () {
                  final newMode = themeMode == ThemeMode.light
                      ? ThemeMode.dark
                      : ThemeMode.light;
                  ref.read(themeModeProvider.notifier).setThemeMode(newMode);
                },
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Button(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(FluentIcons.contact, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      user?.fullName ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                onPressed: () {},
              ),
            ),
          ],
        ),

        // Main Navigation View
        Expanded(
          child: NavigationView(
            pane: NavigationPane(
              selected: _selectedIndex,
              onChanged: (index) => setState(() => _selectedIndex = index),
              displayMode: PaneDisplayMode.open,
              size: const NavigationPaneSize(openWidth: 250),
              header: Container(
                padding: EdgeInsets.all(AppTheme.paddingMedium),
                child: Row(
                  children: [
                    Icon(
                      FluentIcons.health,
                      size: AppTheme.iconSizeLarge,
                      color: FluentTheme.of(context).accentColor,
                    ),
                    const SizedBox(width: AppTheme.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? '',
                            style: AppTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _getRoleInArabic(user?.role ?? ''),
                            style: AppTheme.bodySmall.copyWith(
                              color: FluentTheme.of(
                                context,
                              ).typography.subtitle?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              items: _getNavigationItems(user?.role ?? ''),
              footerItems: [
                PaneItem(
                  icon: const Icon(FluentIcons.sign_out),
                  title: const Text('تسجيل الخروج'),
                  body: const SizedBox.shrink(),
                  onTap: () async {
                    final result = await showDialog<bool>(
                      context: context,
                      builder: (context) => ContentDialog(
                        title: const Text('تسجيل الخروج'),
                        content: const Text(
                          'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
                        ),
                        actions: [
                          Button(
                            child: const Text('إلغاء'),
                            onPressed: () => Navigator.pop(context, false),
                          ),
                          FilledButton(
                            child: const Text('تسجيل الخروج'),
                            onPressed: () => Navigator.pop(context, true),
                          ),
                        ],
                      ),
                    );

                    if (result == true) {
                      await ref.read(authProvider.notifier).logout();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<NavigationPaneItem> _getNavigationItems(String role) {
    // القوائم المشتركة لجميع الأدوار
    final commonItems = <NavigationPaneItem>[
      PaneItem(
        icon: const Icon(FluentIcons.home),
        title: const Text('الرئيسية'),
        body: const DashboardPage(),
      ),
    ];

    // القوائم الخاصة بكل دور
    switch (role) {
      case 'admin':
        // المدير يرى كل شيء
        return [
          ...commonItems,
          PaneItem(
            icon: const Icon(FluentIcons.add_to_shopping_list),
            title: const Text('نقطة البيع'),
            body: const POSScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.product),
            title: const Text('المنتجات'),
            body: const ProductsListScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.package),
            title: const Text('المخزون'),
            body: const InventoryScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.people),
            title: const Text('العملاء'),
            body: const CustomersScreen(),
          ),
          PaneItemSeparator(),
          PaneItem(
            icon: const Icon(FluentIcons.bar_chart_vertical),
            title: const Text('التقارير'),
            body: const ReportsScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('الإعدادات'),
            body: const SettingsScreen(),
          ),
        ];

      case 'cashier':
        // الكاشير: POS، العملاء، التقارير، الإعدادات
        return [
          ...commonItems,
          PaneItem(
            icon: const Icon(FluentIcons.add_to_shopping_list),
            title: const Text('نقطة البيع'),
            body: const POSScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.people),
            title: const Text('العملاء'),
            body: const CustomersScreen(),
          ),
          PaneItemSeparator(),
          PaneItem(
            icon: const Icon(FluentIcons.bar_chart_vertical),
            title: const Text('التقارير'),
            body: const ReportsScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('الإعدادات'),
            body: const SettingsScreen(),
          ),
        ];

      case 'warehouse':
        // المخزن: المنتجات، المخزون، الإعدادات
        return [
          ...commonItems,
          PaneItem(
            icon: const Icon(FluentIcons.product),
            title: const Text('المنتجات'),
            body: const ProductsListScreen(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.package),
            title: const Text('المخزون'),
            body: const InventoryScreen(),
          ),
          PaneItemSeparator(),
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('الإعدادات'),
            body: const SettingsScreen(),
          ),
        ];

      default:
        // في حالة عدم وجود دور محدد، إرجاع القوائم المشتركة فقط
        return commonItems;
    }
  }

  String _getRoleInArabic(String role) {
    switch (role) {
      case 'admin':
        return 'مدير النظام';
      case 'cashier':
        return 'كاشير';
      case 'warehouse':
        return 'مسؤول المخزن';
      default:
        return role;
    }
  }
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers for auto-refresh
    final productsAsync = ref.watch(productsRepositoryProvider);
    final reportsAsync = ref.watch(reportsRepositoryProvider);

    return ScaffoldPage.scrollable(
      header: PageHeader(
        title: const Text('لوحة التحكم'),
        commandBar: Row(
          children: [
            FilledButton(
              child: const Row(
                children: [
                  Icon(FluentIcons.refresh, size: 16),
                  SizedBox(width: 8),
                  Text('تحديث'),
                ],
              ),
              onPressed: () {
                // Invalidate all providers to force refresh
                ref.invalidate(productsRepositoryProvider);
                ref.invalidate(reportsRepositoryProvider);
              },
            ),
          ],
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.paddingMedium),
          child: productsAsync.when(
            data: (products) {
              final lowStockCount = products.where((p) => p.isLowStock).length;

              return reportsAsync.when(
                data: (reports) {
                  return Wrap(
                    spacing: AppTheme.paddingMedium,
                    runSpacing: AppTheme.paddingMedium,
                    children: [
                      _StatCard(
                        title: 'مبيعات اليوم',
                        value:
                            '${reports.todaySales.totalRevenue.toStringAsFixed(2)} ج.م',
                        subtitle: '${reports.todaySales.totalSales} فاتورة',
                        icon: FluentIcons.money,
                        color: AppTheme.successLight,
                      ),
                      _StatCard(
                        title: 'مبيعات الشهر',
                        value:
                            '${reports.monthSales.totalRevenue.toStringAsFixed(2)} ج.م',
                        subtitle: '${reports.monthSales.totalSales} فاتورة',
                        icon: FluentIcons.receipt_processing,
                        color: AppTheme.primaryLight,
                      ),
                      _StatCard(
                        title: 'المنتجات',
                        value: '${products.length}',
                        subtitle: 'إجمالي المنتجات',
                        icon: FluentIcons.product_variant,
                        color: AppTheme.accentLight,
                      ),
                      _StatCard(
                        title: 'تنبيهات المخزون',
                        value: '$lowStockCount',
                        subtitle: 'منتج قارب النفاد',
                        icon: FluentIcons.warning,
                        color: lowStockCount > 0
                            ? AppTheme.warningLight
                            : AppTheme.successLight,
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: ProgressRing()),
                error: (_, __) => _buildDefaultCards(),
              );
            },
            loading: () => const Center(child: ProgressRing()),
            error: (_, __) => _buildDefaultCards(),
          ),
        ),
        const SizedBox(height: AppTheme.paddingMedium),
        Padding(
          padding: const EdgeInsets.all(AppTheme.paddingMedium),
          child: InfoBar(
            title: const Text('مرحباً بك في نظام إدارة الصيدلية'),
            content: const Text(
              'النظام جاهز للاستخدام. يمكنك البدء بإضافة المنتجات من قائمة المنتجات أو البدء بعملية بيع من نقطة البيع.',
            ),
            severity: InfoBarSeverity.info,
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultCards() {
    return Wrap(
      spacing: AppTheme.paddingMedium,
      runSpacing: AppTheme.paddingMedium,
      children: [
        _StatCard(
          title: 'مبيعات اليوم',
          value: '0 ج.م',
          subtitle: '0 فاتورة',
          icon: FluentIcons.money,
          color: AppTheme.successLight,
        ),
        _StatCard(
          title: 'مبيعات الشهر',
          value: '0 ج.م',
          subtitle: '0 فاتورة',
          icon: FluentIcons.receipt_processing,
          color: AppTheme.primaryLight,
        ),
        _StatCard(
          title: 'المنتجات',
          value: '0',
          subtitle: 'إجمالي المنتجات',
          icon: FluentIcons.product_variant,
          color: AppTheme.accentLight,
        ),
        _StatCard(
          title: 'تنبيهات المخزون',
          value: '0',
          subtitle: 'منتج قارب النفاد',
          icon: FluentIcons.warning,
          color: AppTheme.warningLight,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(AppTheme.paddingLarge),
      decoration: BoxDecoration(
        color: FluentTheme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: FluentTheme.of(context).resources.dividerStrokeColorDefault,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.paddingMedium),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Icon(icon, size: AppTheme.iconSizeLarge, color: color),
          ),
          const SizedBox(width: AppTheme.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyMedium.copyWith(
                    color: FluentTheme.of(context).typography.subtitle?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTheme.headlineMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: FluentTheme.of(context).typography.title?.color,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTheme.bodySmall.copyWith(
                      color: FluentTheme.of(context).typography.subtitle?.color,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
