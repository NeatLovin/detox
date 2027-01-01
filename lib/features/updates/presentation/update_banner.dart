import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/env/env.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../data/update_repository.dart';
import '../domain/app_release.dart';

part 'update_banner.g.dart';

/// Latest published build; errors are swallowed (an update check must never
/// break the home screen).
@riverpod
Future<AppRelease?> latestRelease(Ref ref) async {
  try {
    return await ref.watch(updateRepositoryProvider).fetchLatest();
  } catch (_) {
    return null;
  }
}

/// Version dismissed with "Plus tard" during this session.
@Riverpod(keepAlive: true)
class DismissedUpdate extends _$DismissedUpdate {
  @override
  int? build() => null;

  void dismiss(int versionCode) => state = versionCode;
}

/// "New version available" on the home screen. Hidden when up to date.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  Future<void> _install(BuildContext context, AppRelease release) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await launchUrl(
      Uri.parse(release.apkUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.updateOpenFailed)));
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.updateDownloadHint),
        duration: const Duration(seconds: 8),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final release = updateToOffer(
      currentBuild: Env.buildNumber,
      latest: ref.watch(latestReleaseProvider).value,
      dismissedBuild: ref.watch(dismissedUpdateProvider),
    );
    if (release == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
      decoration: BoxDecoration(color: c.day, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.updateTitle, style: text.titleMedium),
          if (release.notes case final notes? when notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 2),
              child: Text(notes, style: text.bodySmall),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () =>
                    ref.read(dismissedUpdateProvider.notifier).dismiss(release.versionCode),
                child: Text(l10n.updateLater),
              ),
              TextButton(
                onPressed: () => _install(context, release),
                child: Text(l10n.updateInstall),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
