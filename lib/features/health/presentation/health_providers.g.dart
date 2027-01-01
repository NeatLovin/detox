// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(healthState)
final healthStateProvider = HealthStateProvider._();

final class HealthStateProvider
    extends
        $FunctionalProvider<
          AsyncValue<HealthState>,
          HealthState,
          FutureOr<HealthState>
        >
    with $FutureModifier<HealthState>, $FutureProvider<HealthState> {
  HealthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthStateHash();

  @$internal
  @override
  $FutureProviderElement<HealthState> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<HealthState> create(Ref ref) {
    return healthState(ref);
  }
}

String _$healthStateHash() => r'431d10440b311b1c1f1381d1bc221a5337f96644';

/// Fills steps, sleep and sport from Health Connect: today's values, and the
/// sport of the last days the app was not opened. Returns how many values
/// were written. Run by the home shell, again each time the app comes back.
///
/// Kept alive, and every dependency is read before the first await: this can
/// take seconds, and a disposed ref may no longer be used.

@ProviderFor(healthSync)
final healthSyncProvider = HealthSyncProvider._();

/// Fills steps, sleep and sport from Health Connect: today's values, and the
/// sport of the last days the app was not opened. Returns how many values
/// were written. Run by the home shell, again each time the app comes back.
///
/// Kept alive, and every dependency is read before the first await: this can
/// take seconds, and a disposed ref may no longer be used.

final class HealthSyncProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Fills steps, sleep and sport from Health Connect: today's values, and the
  /// sport of the last days the app was not opened. Returns how many values
  /// were written. Run by the home shell, again each time the app comes back.
  ///
  /// Kept alive, and every dependency is read before the first await: this can
  /// take seconds, and a disposed ref may no longer be used.
  HealthSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'healthSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$healthSyncHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return healthSync(ref);
  }
}

String _$healthSyncHash() => r'b144949359e10af4d858209678890988f2ff9a7a';
