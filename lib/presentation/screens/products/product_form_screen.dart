import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/product.dart';
import '../../providers/products_provider.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final Product? product; // null = new product, not null = edit product

  const ProductFormScreen({this.product, super.key});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _barcodeController;
  late TextEditingController _descriptionController;
  late TextEditingController _manufacturerController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _quantityController;
  late TextEditingController _reorderLevelController;
  late TextEditingController _unitController;

  int? _selectedCategoryId;
  DateTime? _expiryDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;

    _nameController = TextEditingController(text: p?.name ?? '');
    _barcodeController = TextEditingController(text: p?.barcode ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _manufacturerController = TextEditingController(
      text: p?.manufacturer ?? '',
    );
    _purchasePriceController = TextEditingController(
      text: p?.purchasePrice.toString() ?? '',
    );
    _sellingPriceController = TextEditingController(
      text: p?.sellingPrice.toString() ?? '',
    );
    _quantityController = TextEditingController(
      text: p?.quantity.toString() ?? '0',
    );
    _reorderLevelController = TextEditingController(
      text: p?.reorderLevel.toString() ?? '10',
    );
    _unitController = TextEditingController(text: p?.unit ?? 'قطعة');

    _selectedCategoryId = p?.categoryId;
    _expiryDate = p?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _descriptionController.dispose();
    _manufacturerController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _quantityController.dispose();
    _reorderLevelController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesRepositoryProvider);
    final isEdit = widget.product != null;

    return ContentDialog(
      constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
      title: Text(isEdit ? 'تعديل منتج' : 'إضافة منتج جديد'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Name
              InfoLabel(
                label: 'اسم المنتج *',
                child: TextFormBox(
                  controller: _nameController,
                  placeholder: 'مثال: بانادول اكسترا',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال اسم المنتج';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Barcode & Category Row
              Row(
                children: [
                  Expanded(
                    child: InfoLabel(
                      label: 'الباركود',
                      child: TextFormBox(
                        controller: _barcodeController,
                        placeholder: '123456789',
                      
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoLabel(
                      label: 'التصنيف',
                      child: categoriesAsync.when(
                        data: (categories) => ComboBox<int>(
                          value: _selectedCategoryId,
                          placeholder: const Text('اختر التصنيف'),
                          items: categories
                              .map(
                                (cat) => ComboBoxItem<int>(
                                  value: cat.id,
                                  child: Text(cat.name),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => _selectedCategoryId = val);
                          },
                        ),
                        loading: () => const ProgressRing(),
                        error: (_, __) => const Text('خطأ في التحميل'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Manufacturer
              InfoLabel(
                label: 'الشركة المصنعة',
                child: TextFormBox(
                  controller: _manufacturerController,
                  placeholder: 'مثال: GSK',
                ),
              ),
              const SizedBox(height: 12),

              // Description
              InfoLabel(
                label: 'الوصف',
                child: TextFormBox(
                  controller: _descriptionController,
                  placeholder: 'وصف المنتج...',
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 12),

              // Prices Row
              Row(
                children: [
                  Expanded(
                    child: InfoLabel(
                      label: 'سعر الشراء *',
                      child: TextFormBox(
                        controller: _purchasePriceController,
                        placeholder: '0.00',
                        suffix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text('ج.م'),
                        ),
                       
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'مطلوب';
                          }
                          if (double.tryParse(value) == null) {
                            return 'رقم غير صحيح';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoLabel(
                      label: 'سعر البيع *',
                      child: TextFormBox(
                        controller: _sellingPriceController,
                        placeholder: '0.00',
                        suffix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text('ج.م'),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'مطلوب';
                          }
                          if (double.tryParse(value) == null) {
                            return 'رقم غير صحيح';
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quantity, Reorder Level, Unit Row
              Row(
                children: [
                  Expanded(
                    child: InfoLabel(
                      label: 'الكمية',
                      child: TextFormBox(
                        controller: _quantityController,
                        placeholder: '0',
                      
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoLabel(
                      label: 'حد إعادة الطلب',
                      child: TextFormBox(
                        controller: _reorderLevelController,
                        placeholder: '10',
                      
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoLabel(
                      label: 'الوحدة',
                      child: TextFormBox(
                        controller: _unitController,
                        placeholder: 'قطعة',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Expiry Date
              InfoLabel(
                label: 'تاريخ انتهاء الصلاحية',
                child: DatePicker(
                  selected: _expiryDate,
                  header: 'اختر التاريخ',
                  onChanged: (date) {
                    setState(() => _expiryDate = date);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Button(
          child: const Text('إلغاء'),
          onPressed: () => Navigator.pop(context),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _saveProduct,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: ProgressRing(strokeWidth: 2),
                )
              : Text(isEdit ? 'حفظ التعديلات' : 'إضافة'),
        ),
      ],
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.product == null) {
        // Add new product
        await ref
            .read(productsRepositoryProvider.notifier)
            .addProduct(
              name: _nameController.text.trim(),
              barcode: _barcodeController.text.trim().isEmpty
                  ? null
                  : _barcodeController.text.trim(),
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
              categoryId: _selectedCategoryId,
              manufacturer: _manufacturerController.text.trim().isEmpty
                  ? null
                  : _manufacturerController.text.trim(),
              purchasePrice: double.parse(_purchasePriceController.text),
              sellingPrice: double.parse(_sellingPriceController.text),
              quantity: double.tryParse(_quantityController.text) ?? 0,
              reorderLevel: double.tryParse(_reorderLevelController.text) ?? 10,
              expiryDate: _expiryDate,
              unit: _unitController.text.trim().isEmpty
                  ? 'قطعة'
                  : _unitController.text.trim(),
            );
      } else {
        // Update existing product
        await ref
            .read(productsRepositoryProvider.notifier)
            .updateProduct(
              id: widget.product!.id,
              name: _nameController.text.trim(),
              barcode: _barcodeController.text.trim().isEmpty
                  ? null
                  : _barcodeController.text.trim(),
              description: _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
              categoryId: _selectedCategoryId,
              manufacturer: _manufacturerController.text.trim().isEmpty
                  ? null
                  : _manufacturerController.text.trim(),
              purchasePrice: double.parse(_purchasePriceController.text),
              sellingPrice: double.parse(_sellingPriceController.text),
              quantity: double.tryParse(_quantityController.text) ?? 0,
              reorderLevel: double.tryParse(_reorderLevelController.text) ?? 10,
              expiryDate: _expiryDate,
              unit: _unitController.text.trim().isEmpty
                  ? 'قطعة'
                  : _unitController.text.trim(),
            );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => ContentDialog(
            title: const Text('خطأ'),
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            actions: [
              FilledButton(
                child: const Text('حسناً'),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
