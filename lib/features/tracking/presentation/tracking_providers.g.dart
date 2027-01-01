// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracking_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(myRelapses)
final myRelapsesProvider = MyRelapsesProvider._();

final class MyRelapsesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Relapse>>,
          List<Relapse>,
          FutureOr<List<Relapse>>
        >
    with $FutureModifier<List<Relapse>>, $FutureProvider<List<Relapse>> {
  MyRelapsesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myRelapsesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myRelapsesHash();

  @$internal
  @override
  $FutureProviderElement<List<Relapse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Relapse>> create(Ref ref) {
    return myRelapses(ref);
  }
}

String _$myRelapsesHash() => r'3a518256ea1a80d2fe2df6e647cc99ca5dfe3b20';

/// Sport days and when sport started to be followed, archived habits included.

@ProviderFor(mySport)
final mySportProvider = MySportProvider._();

/// Sport days and when sport started to be followed, archived habits included.

final class MySportProvider
    extends
        $FunctionalProvider<
          AsyncValue<({Set<String> days, DateTime? since})>,
          ({Set<String> days, DateTime? since}),
          FutureOr<({Set<String> days, DateTime? since})>
        >
    with
        $FutureModifier<({Set<String> days, DateTime? since})>,
        $FutureProvider<({Set<String> days, DateTime? since})> {
  /// Sport days and when sport started to be followed, archived habits included.
  MySportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mySportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mySportHash();

  @$internal
  @override
  $FutureProviderElement<({Set<String> days, DateTime? since})> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<({Set<String> days, DateTime? since})> create(Ref ref) {
    return mySport(ref);
  }
}

String _$mySportHash() => r'6f9db9d8e91babd6c0fee11b229b8438058ce457';

@ProviderFor(myHistory)
final myHistoryProvider = MyHistoryProvider._();

final class MyHistoryProvider
    extends $FunctionalProvider<AsyncValue<History>, History, FutureOr<History>>
    with $FutureModifier<History>, $FutureProvider<History> {
  MyHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myHistoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myHistoryHash();

  @$internal
  @override
  $FutureProviderElement<History> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<History> create(Ref ref) {
    return myHistory(ref);
  }
}

String _$myHistoryHash() => r'1a339ffc2b0cf1f70b4118caff0f747dff3589c2';

@ProviderFor(playerHistory)
final playerHistoryProvider = PlayerHistoryFamily._();

final class PlayerHistoryProvider
    extends $FunctionalProvider<AsyncValue<History>, History, FutureOr<History>>
    with $FutureModifier<History>, $FutureProvider<History> {
  PlayerHistoryProvider._({
    required PlayerHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'playerHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playerHistoryHash();

  @override
  String toString() {
    return r'playerHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<History> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<History> create(Ref ref) {
    final argument = this.argument as String;
    return playerHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlayerHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playerHistoryHash() => r'4f47556fe737116f64fedf46a4520b25596ed218';

final class PlayerHistoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<History>, String> {
  PlayerHistoryFamily._()
    : super(
        retry: null,
        name: r'playerHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlayerHistoryProvider call(String userId) =>
      PlayerHistoryProvider._(argument: userId, from: this);

  @override
  String toString() => r'playerHistoryProvider';
}

@ProviderFor(sportWeek)
final sportWeekProvider = SportWeekProvider._();

final class SportWeekProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  SportWeekProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sportWeekProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sportWeekHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    return sportWeek(ref);
  }
}

String _$sportWeekHash() => r'96c2e688e4d08d29a7011141c700c06d2329a1f0';
