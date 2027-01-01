import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'day.dart';

part 'clock.g.dart';

/// Local one-second ticker driving the live timers. No network involved.
@riverpod
Stream<DateTime> nowTicker(Ref ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
}

/// The current day. The home shell refreshes it when the app comes back on a
/// new one, and everything that depends on the day follows.
@Riverpod(keepAlive: true)
DateTime today(Ref ref) => dayOf(DateTime.now());
