import 'package:fluent_ui/fluent_ui.dart';
import 'package:fluent_ui/fluent_ui.dart'as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/customer.dart';
import '../../providers/customers_provider.dart';
import 'customer_form_dialog.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersRepositoryProvider);
    final filteredCustomers = ref.watch(filteredCustomersProvider);

    return ScaffoldPage(
      header: PageHeader(
        title: const Text('إدارة العملاء'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('إضافة عميل'),
              onPressed: () => _showCustomerForm(context),
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('تحديث'),
              onPressed: () {
                ref.invalidate(customersRepositoryProvider);
              },
            ),
          ],
        ),
      ),
      content: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppTheme.paddingMedium),
            child: TextBox(
              controller: _searchController,
              placeholder: 'ابحث عن عميل بالاسم أو رقم الهاتف...',
              prefix: const Padding(
                padding: EdgeInsets.only(left: 8, right: 8),
                child: Icon(FluentIcons.search, size: 16),
              ),
              onChanged: (value) {
                ref.read(customerSearchQueryProvider.notifier).setQuery(value);
              },
            ),
          ),

          // Customers List
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                if (filteredCustomers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          FluentIcons.people,
                          size: 64,
                          color: Colors.grey[100],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchController.text.isEmpty
                              ? 'لا يوجد عملاء'
                              : 'لا توجد نتائج',
                          style: AppTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (_searchController.text.isEmpty)
                          FilledButton(
                            onPressed: () => _showCustomerForm(context),
                            child: const Text('إضافة أول عميل'),
                          ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppTheme.paddingMedium),
                  itemCount: filteredCustomers.length,
                  itemBuilder: (context, index) {
                    final customer = filteredCustomers[index];
                    return _CustomerCard(
                      customer: customer,
                      onEdit: () =>
                          _showCustomerForm(context, customer: customer),
                      onDelete: () => _deleteCustomer(customer),
                    );
                  },
                );
              },
              loading: () => const Center(child: ProgressRing()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     Icon(FluentIcons.error, size: 48, color: ui.Colors.red),
                    const SizedBox(height: 16),
                    Text('حدث خطأ: $error'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCustomerForm(
    BuildContext context, {
    Customer? customer,
  }) async {
    await showDialog(
      context: context,
      builder: (context) => CustomerFormDialog(customer: customer),
    );
  }

  Future<void> _deleteCustomer(Customer customer) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف العميل "${customer.name}"؟'),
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

    if (result == true) {
      try {
        await ref
            .read(customersRepositoryProvider.notifier)
            .deleteCustomer(customer.id);
        if (mounted) {
          displayInfoBar(
            context,
            builder: (context, close) => InfoBar(
              title: const Text('تم الحذف'),
              content: Text('تم حذف العميل "${customer.name}" بنجاح'),
              severity: InfoBarSeverity.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          displayInfoBar(
            context,
            builder: (context, close) => InfoBar(
              title: const Text('خطأ'),
              content: Text('فشل حذف العميل: $e'),
              severity: InfoBarSeverity.error,
            ),
          );
        }
      }
    }
  }
}

class _CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerCard({
    required this.customer,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingSmall),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.primaryLight.withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(FluentIcons.contact, color: AppTheme.primaryLight),
        ),
        title: Text(
          customer.name,
          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (customer.phone != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(FluentIcons.phone, size: 12),
                  const SizedBox(width: 4),
                  Text(customer.phone!),
                ],
              ),
            ],
            if (customer.email != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(FluentIcons.mail, size: 12),
                  const SizedBox(width: 4),
                  Text(customer.email!),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Text(
              'تاريخ التسجيل: ${DateFormat('yyyy-MM-dd').format(customer.createdAt)}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        trailing: Row(
          children: [
            if (customer.accountBalance != 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: customer.accountBalance > 0
                      ? AppTheme.successLight.withOpacity(0.1)
                      : AppTheme.dangerLight.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${customer.accountBalance.toStringAsFixed(2)} ج.م',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: customer.accountBalance > 0
                        ? AppTheme.successLight
                        : AppTheme.dangerLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            IconButton(
              icon: const Icon(FluentIcons.edit, size: 16),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(FluentIcons.delete, size: 16),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
