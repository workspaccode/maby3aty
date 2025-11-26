// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reports_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ReportsRepository)
const reportsRepositoryProvider = ReportsRepositoryProvider._();

final class ReportsRepositoryProvider
    extends $AsyncNotifierProvider<ReportsRepository, ReportsData> {
  const ReportsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reportsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reportsRepositoryHash();

  @$internal
  @override
  ReportsRepository create() => ReportsRepository();
}

String _$reportsRepositoryHash() => r'23fcc08114ddb999dac3d18b563e2fe49f11e20c';

abstract class _$ReportsRepository extends $AsyncNotifier<ReportsData> {
  FutureOr<ReportsData> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<ReportsData>, ReportsData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ReportsData>, ReportsData>,
              AsyncValue<ReportsData>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
