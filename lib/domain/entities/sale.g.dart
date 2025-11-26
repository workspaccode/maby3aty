// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Sale _$SaleFromJson(Map<String, dynamic> json) => _Sale(
  id: (json['id'] as num).toInt(),
  customerId: (json['customerId'] as num?)?.toInt(),
  customerName: json['customerName'] as String?,
  userId: (json['userId'] as num).toInt(),
  userName: json['userName'] as String?,
  totalAmount: (json['totalAmount'] as num).toDouble(),
  discount: (json['discount'] as num?)?.toDouble() ?? 0,
  finalAmount: (json['finalAmount'] as num).toDouble(),
  paymentMethod: json['paymentMethod'] as String,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$SaleToJson(_Sale instance) => <String, dynamic>{
  'id': instance.id,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'userId': instance.userId,
  'userName': instance.userName,
  'totalAmount': instance.totalAmount,
  'discount': instance.discount,
  'finalAmount': instance.finalAmount,
  'paymentMethod': instance.paymentMethod,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
  'items': instance.items,
};

_SaleItem _$SaleItemFromJson(Map<String, dynamic> json) => _SaleItem(
  id: (json['id'] as num).toInt(),
  saleId: (json['saleId'] as num).toInt(),
  productId: (json['productId'] as num).toInt(),
  productName: json['productName'] as String,
  quantity: (json['quantity'] as num).toDouble(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  totalPrice: (json['totalPrice'] as num).toDouble(),
  discount: (json['discount'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$SaleItemToJson(_SaleItem instance) => <String, dynamic>{
  'id': instance.id,
  'saleId': instance.saleId,
  'productId': instance.productId,
  'productName': instance.productName,
  'quantity': instance.quantity,
  'unitPrice': instance.unitPrice,
  'totalPrice': instance.totalPrice,
  'discount': instance.discount,
};
