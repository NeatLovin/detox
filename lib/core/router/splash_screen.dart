import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/detox_mark.dart';
import '../../shared/widgets/empty_state.dart';
import '../session/session_gate.dart';
import '../session/session_providers.dart';

/// Same picture as the native splash while the session loads.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gate = ref.watch(sessionGateProvider);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: gate == SessionGate.error
                ? ErrorState(
                    error: ref.read(currentProfileProvider).error ?? '',
                    onRetry: () => ref.invalidate(currentProfileProvider),
                  )
                : const DetoxMark(size: 96),
          ),
        ),
      ),
    );
  }
}
