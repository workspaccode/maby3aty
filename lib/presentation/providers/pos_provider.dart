import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/product.dart';
import '../../domain/entities/sale.dart';

part 'pos_provider.g.dart';

// Cart Item Model
class CartItem {
  final Product product;
  final double quantity;
  final double discount;

  CartItem({required this.product, required this.quantity, this.discount = 0});

  double get subtotal => product.sellingPrice * quantity;
  double get discountAmount => subtotal * (discount / 100);
  double get total => subtotal - discountAmount;

  CartItem copyWith({Product? product, double? quantity, double? discount}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      discount: discount ?? this.discount,
    );
  }
}

// POS Cart Provider
@riverpod
class PosCart extends _$PosCart {
  @override
  List<CartItem> build() => [];

  void addProduct(Product product, {double quantity = 1}) {
    final existingIndex = state.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      // Update quantity if product already in cart
      final updatedItem = state[existingIndex].copyWith(
        quantity: state[existingIndex].quantity + quantity,
      );
      state = [
        ...state.sublist(0, existingIndex),
        updatedItem,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // Add new item
      state = [...state, CartItem(product: product, quantity: quantity)];
    }
  }

  void removeProduct(int productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void updateQuantity(int productId, double quantity) {
    if (quantity <= 0) {
      removeProduct(productId);
      return;
    }

    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final updatedItem = state[index].copyWith(quantity: quantity);
      state = [
        ...state.sublist(0, index),
        updatedItem,
        ...state.sublist(index + 1),
      ];
    }
  }

  void updateDiscount(int productId, double discount) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final updatedItem = state[index].copyWith(discount: discount);
      state = [
        ...state.sublist(0, index),
        updatedItem,
        ...state.sublist(index + 1),
      ];
    }
  }

  void clear() {
    state = [];
  }

  double get subtotal => state.fold(0, (sum, item) => sum + item.subtotal);
  double get totalDiscount =>
      state.fold(0, (sum, item) => sum + item.discountAmount);
  double get total => state.fold(0, (sum, item) => sum + item.total);
  int get itemCount => state.length;
}

// Payment Method Selection Provider
@riverpod
class SelectedPaymentMethod extends _$SelectedPaymentMethod {
  @override
  PaymentMethod build() => PaymentMethod.cash;

  void setMethod(PaymentMethod method) {
    state = method;
  }
}

// Customer ID for current sale
@riverpod
class SelectedCustomerId extends _$SelectedCustomerId {
  @override
  int? build() => null;

  void setCustomer(int? customerId) {
    state = customerId;
  }
}
