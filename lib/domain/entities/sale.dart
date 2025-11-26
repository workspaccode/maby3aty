import 'package:freezed_annotation/freezed_annotation.dart';

part 'sale.freezed.dart';
part 'sale.g.dart';

@freezed
abstract class Sale with _$Sale {
  const factory Sale({
    required int id,
    int? customerId,
    String? customerName,
    required int userId,
    String? userName,
    required double totalAmount,
    @Default(0) double discount,
    required double finalAmount,
    required String paymentMethod,
    String? notes,
    required DateTime createdAt,
    @Default([]) List<SaleItem> items,
  }) = _Sale;

  factory Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);
}

@freezed
abstract class SaleItem with _$SaleItem {
  const factory SaleItem({
    required int id,
    required int saleId,
    required int productId,
    required String productName,
    required double quantity,
    required double unitPrice,
    required double totalPrice,
    @Default(0) double discount,
  }) = _SaleItem;

  factory SaleItem.fromJson(Map<String, dynamic> json) => _$SaleItemFromJson(json);
}

enum PaymentMethod {
  cash('cash', 'نقدي'),
  card('card', 'بطاقة'),
  credit('credit', 'آجل');

  const PaymentMethod(this.value, this.arabicName);
  final String value;
  final String arabicName;

  static PaymentMethod fromString(String method) {
    return PaymentMethod.values.firstWhere(
      (m) => m.value == method,
      orElse: () => PaymentMethod.cash,
    );
  }
}
