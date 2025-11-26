// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customers_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CustomersRepository)
const customersRepositoryProvider = CustomersRepositoryProvider._();

final class CustomersRepositoryProvider
    extends $AsyncNotifierProvider<CustomersRepository, List<Customer>> {
  const CustomersRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customersRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customersRepositoryHash();

  @$internal
  @override
  CustomersRepository create() => CustomersRepository();
}

String _$customersRepositoryHash() =>
    r'a45228210c13ff5eb4a271fd8ba83f28bfd66266';

abstract class _$CustomersRepository extends $AsyncNotifier<List<Customer>> {
  FutureOr<List<Customer>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<List<Customer>>, List<Customer>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Customer>>, List<Customer>>,
              AsyncValue<List<Customer>>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(CustomerSearchQuery)
const customerSearchQueryProvider = CustomerSearchQueryProvider._();

final class CustomerSearchQueryProvider
    extends $NotifierProvider<CustomerSearchQuery, String> {
  const CustomerSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customerSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customerSearchQueryHash();

  @$internal
  @override
  CustomerSearchQuery create() => CustomerSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$customerSearchQueryHash() =>
    r'68c39cd47e50c380b1e496ccd61281ce3a4b7fbc';

abstract class _$CustomerSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(filteredCustomers)
const filteredCustomersProvider = FilteredCustomersProvider._();

final class FilteredCustomersProvider
    extends $FunctionalProvider<List<Customer>, List<Customer>, List<Customer>>
    with $Provider<List<Customer>> {
  const FilteredCustomersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredCustomersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredCustomersHash();

  @$internal
  @override
  $ProviderElement<List<Customer>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Customer> create(Ref ref) {
    return filteredCustomers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Customer> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Customer>>(value),
    );
  }
}

String _$filteredCustomersHash() => r'fb41ac5f45dfcd431641a3df4f5ed6ea66ed02ff';
