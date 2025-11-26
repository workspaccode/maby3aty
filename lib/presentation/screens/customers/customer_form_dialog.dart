import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/customer.dart';
import '../../providers/customers_provider.dart';

class CustomerFormDialog extends ConsumerStatefulWidget {
  final Customer? customer;

  const CustomerFormDialog({super.key, this.customer});

  @override
  ConsumerState<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends ConsumerState<CustomerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _emailController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name);
    _phoneController = TextEditingController(text: widget.customer?.phone);
    _addressController = TextEditingController(text: widget.customer?.address);
    _emailController = TextEditingController(text: widget.customer?.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.customer != null;

    return ContentDialog(
      title: Text(isEditing ? 'تعديل عميل' : 'إضافة عميل جديد'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              InfoLabel(
                label: 'اسم العميل *',
                child: TextBox(
                  controller: _nameController,
                  placeholder: 'أدخل اسم العميل',
                  enabled: !_isLoading,
                ),
              ),
              const SizedBox(height: 16),

              // Phone
              InfoLabel(
                label: 'رقم الهاتف',
                child: TextBox(
                  controller: _phoneController,
                  placeholder: 'أدخل رقم الهاتف',
                  enabled: !_isLoading,
                ),
              ),
              const SizedBox(height: 16),

              // Email
              InfoLabel(
                label: 'البريد الإلكتروني',
                child: TextBox(
                  controller: _emailController,
                  placeholder: 'أدخل البريد الإلكتروني',
                  enabled: !_isLoading,
                ),
              ),
              const SizedBox(height: 16),

              // Address
              InfoLabel(
                label: 'العنوان',
                child: TextBox(
                  controller: _addressController,
                  placeholder: 'أدخل العنوان',
                  maxLines: 3,
                  enabled: !_isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Button(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _saveCustomer,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: ProgressRing(strokeWidth: 2),
                )
              : Text(isEditing ? 'حفظ التعديلات' : 'إضافة'),
        ),
      ],
    );
  }

  Future<void> _saveCustomer() async {
    if (_nameController.text.trim().isEmpty) {
      await showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: const Text('خطأ'),
          content: const Text('يرجى إدخال اسم العميل'),
          actions: [
            FilledButton(
              child: const Text('حسناً'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.customer != null) {
        // Update existing customer
        await ref
            .read(customersRepositoryProvider.notifier)
            .updateCustomer(
              id: widget.customer!.id,
              name: _nameController.text.trim(),
              phone: _phoneController.text.trim().isNotEmpty
                  ? _phoneController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              address: _addressController.text.trim().isNotEmpty
                  ? _addressController.text.trim()
                  : null,
            );
      } else {
        // Add new customer
        await ref
            .read(customersRepositoryProvider.notifier)
            .addCustomer(
              name: _nameController.text.trim(),
              phone: _phoneController.text.trim().isNotEmpty
                  ? _phoneController.text.trim()
                  : null,
              email: _emailController.text.trim().isNotEmpty
                  ? _emailController.text.trim()
                  : null,
              address: _addressController.text.trim().isNotEmpty
                  ? _addressController.text.trim()
                  : null,
            );
      }

      if (mounted) {
        Navigator.pop(context);
        displayInfoBar(
          context,
          builder: (context, close) => InfoBar(
            title: Text(
              widget.customer != null ? 'تم التعديل بنجاح' : 'تم الإضافة بنجاح',
            ),
            content: Text(
              'تم ${widget.customer != null ? 'تعديل' : 'إضافة'} العميل "${_nameController.text.trim()}"',
            ),
            severity: InfoBarSeverity.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('خطأ'),
            content: Text('فشلت العملية: $e'),
            actions: [
              FilledButton(
                child: const Text('حسناً'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    }
  }
}
