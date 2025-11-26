import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
abstract class Product with _$Product {
  const factory Product({
    required int id,
    required String name,
    String? barcode,
    String? description,
    int? categoryId,
    String? categoryName,
    String? manufacturer,
    required double purchasePrice,
    required double sellingPrice,
    @Default(0) double quantity,
    @Default(10) double reorderLevel,
    DateTime? expiryDate,
    String? imagePath,
    @Default('قطعة') String unit,
    @Default(true) bool isActive,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}

// Product extensions للحسابات
extension ProductExtensions on Product {
  // هل المنتج قارب على الانتهاء؟
  bool get isLowStock => quantity <= reorderLevel;
  
  // هل المنتج منتهي الصلاحية؟
  bool get isExpired {
    if (expiryDate == null) return false;
    return DateTime.now().isAfter(expiryDate!);
  }
  
  // هل قارب على انتهاء الصلاحية (شهرين)؟
  bool get isNearExpiry {
    if (expiryDate == null) return false;
    final twoMonthsFromNow = DateTime.now().add(const Duration(days: 60));
    return expiryDate!.isBefore(twoMonthsFromNow) && !isExpired;
  }
  
  // الربح من القطعة الواحدة
  double get profitPerUnit => sellingPrice - purchasePrice;
  
  // نسبة الربح
  double get profitMargin {
    if (purchasePrice == 0) return 0;
    return ((sellingPrice - purchasePrice) / purchasePrice) * 100;
  }
}
