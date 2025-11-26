// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SalesRepository)
const salesRepositoryProvider = SalesRepositoryProvider._();

final class SalesRepositoryProvider
    extends $AsyncNotifierProvider<SalesRepository, List<Sale>> {
  const SalesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'salesRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$salesRepositoryHash();

  @$internal
  @override
  SalesRepository create() => SalesRepository();
}

String _$salesRepositoryHash() => r'2461cbc6b4142edea72df18f9e8fc140675881a1';

abstract class _$SalesRepository extends $AsyncNotifier<List<Sale>> {
  FutureOr<List<Sale>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<List<Sale>>, List<Sale>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Sale>>, List<Sale>>,
              AsyncValue<List<Sale>>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
