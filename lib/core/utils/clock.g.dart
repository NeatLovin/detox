// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Local one-second ticker driving the live timers. No network involved.

@ProviderFor(nowTicker)
final nowTickerProvider = NowTickerProvider._();

/// Local one-second ticker driving the live timers. No network involved.

final class NowTickerProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime>, DateTime, Stream<DateTime>>
    with $FutureModifier<DateTime>, $StreamProvider<DateTime> {
  /// Local one-second ticker driving the live timers. No network involved.
  NowTickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nowTickerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nowTickerHash();

  @$internal
  @override
  $StreamProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime> create(Ref ref) {
    return nowTicker(ref);
  }
}

String _$nowTickerHash() => r'13ec132505093ef6cc5bddf21f0b284815721642';

/// The current day. The home shell refreshes it when the app comes back on a
/// new one, and everything that depends on the day follows.

@ProviderFor(today)
final todayProvider = TodayProvider._();

/// The current day. The home shell refreshes it when the app comes back on a
/// new one, and everything that depends on the day follows.

final class TodayProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The current day. The home shell refreshes it when the app comes back on a
  /// new one, and everything that depends on the day follows.
  TodayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return today(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$todayHash() => r'7a698ecc723cb44d895da94280c8513712d7232f';
