// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  barcode: json['barcode'] as String?,
  description: json['description'] as String?,
  categoryId: (json['categoryId'] as num?)?.toInt(),
  categoryName: json['categoryName'] as String?,
  manufacturer: json['manufacturer'] as String?,
  purchasePrice: (json['purchasePrice'] as num).toDouble(),
  sellingPrice: (json['sellingPrice'] as num).toDouble(),
  quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
  reorderLevel: (json['reorderLevel'] as num?)?.toDouble() ?? 10,
  expiryDate: json['expiryDate'] == null
      ? null
      : DateTime.parse(json['expiryDate'] as String),
  imagePath: json['imagePath'] as String?,
  unit: json['unit'] as String? ?? 'قطعة',
  isActive: json['isActive'] as bool? ?? true,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'barcode': instance.barcode,
  'description': instance.description,
  'categoryId': instance.categoryId,
  'categoryName': instance.categoryName,
  'manufacturer': instance.manufacturer,
  'purchasePrice': instance.purchasePrice,
  'sellingPrice': instance.sellingPrice,
  'quantity': instance.quantity,
  'reorderLevel': instance.reorderLevel,
  'expiryDate': instance.expiryDate?.toIso8601String(),
  'imagePath': instance.imagePath,
  'unit': instance.unit,
  'isActive': instance.isActive,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
