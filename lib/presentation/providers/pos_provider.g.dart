// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PosCart)
const posCartProvider = PosCartProvider._();

final class PosCartProvider extends $NotifierProvider<PosCart, List<CartItem>> {
  const PosCartProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'posCartProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$posCartHash();

  @$internal
  @override
  PosCart create() => PosCart();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<CartItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<CartItem>>(value),
    );
  }
}

String _$posCartHash() => r'a01c6266bcf0505186192dc1a26adf04bee37b45';

abstract class _$PosCart extends $Notifier<List<CartItem>> {
  List<CartItem> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<List<CartItem>, List<CartItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<CartItem>, List<CartItem>>,
              List<CartItem>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(SelectedPaymentMethod)
const selectedPaymentMethodProvider = SelectedPaymentMethodProvider._();

final class SelectedPaymentMethodProvider
    extends $NotifierProvider<SelectedPaymentMethod, PaymentMethod> {
  const SelectedPaymentMethodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedPaymentMethodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedPaymentMethodHash();

  @$internal
  @override
  SelectedPaymentMethod create() => SelectedPaymentMethod();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PaymentMethod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PaymentMethod>(value),
    );
  }
}

String _$selectedPaymentMethodHash() =>
    r'd13397cd9a11e13c5f58958666f19914d2fc4f9e';

abstract class _$SelectedPaymentMethod extends $Notifier<PaymentMethod> {
  PaymentMethod build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<PaymentMethod, PaymentMethod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PaymentMethod, PaymentMethod>,
              PaymentMethod,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(SelectedCustomerId)
const selectedCustomerIdProvider = SelectedCustomerIdProvider._();

final class SelectedCustomerIdProvider
    extends $NotifierProvider<SelectedCustomerId, int?> {
  const SelectedCustomerIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedCustomerIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedCustomerIdHash();

  @$internal
  @override
  SelectedCustomerId create() => SelectedCustomerId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedCustomerIdHash() =>
    r'7347cb51ee83c0aff3c382a446a90d445d7198f2';

abstract class _$SelectedCustomerId extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
