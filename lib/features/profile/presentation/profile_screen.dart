import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_mode_controller.dart';
import '../../../shared/widgets/marks.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/presentation/addiction_providers.dart';
import '../../gamification/domain/badges.dart';
import '../../gamification/domain/leveling.dart';
import '../../gamification/presentation/engagement_providers.dart';
import '../../health/data/health_repository.dart';
import '../../health/presentation/health_providers.dart';
import '../../notifications/domain/notification_prefs.dart';
import '../../quests/presentation/habit_text.dart';
import '../../quests/presentation/quest_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/presentation/appearance_sheet.dart';
import '../../settings/presentation/donation_sheet.dart';
import '../data/motivation_repository.dart';
import '../data/profile_repository.dart';

enum _Setting { isPrivate, notifyReminders }

/// Who the player is, what they follow, and the settings of the app.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Values switched by the player but not confirmed by the server yet.
  final _pending = <_Setting, bool>{};

  Future<void> _toggle(_Setting setting, bool value) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final profile = ref.read(currentProfileProvider).value;
    if (profile == null) return;
    setState(() => _pending[setting] = value);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateSettings(
            userId: profile.id,
            isPrivate: setting == _Setting.isPrivate ? value : null,
            // The line under the switch says what a public profile shows.
            historyVisible: setting == _Setting.isPrivate && !value ? true : null,
            notifyReminders: setting == _Setting.notifyReminders ? value : null,
          );
      if (!mounted) return;
      ref.invalidate(currentProfileProvider);
      await ref.read(currentProfileProvider.future);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    } finally {
      if (mounted) setState(() => _pending.remove(setting));
    }
  }

  Future<void> _connectHealth(HealthState state) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(healthRepositoryProvider);
    try {
      if (state.availability == HealthAvailability.notInstalled) {
        await repo.install();
      } else if (!await repo.requestAccess()) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.healthDenied)));
      }
      if (!mounted) return;
      ref.invalidate(healthStateProvider);
      ref.invalidate(healthSyncProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(l10n, error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(currentProfileProvider).value;
    final stats = ref.watch(playerStatsProvider).value;
    final level = stats == null ? null : LevelProgress.fromXp(stats.xp);
    final addictions = ref.watch(activeAddictionsProvider).value;
    final habits = ref.watch(activeQuestsProvider).value;
    final reasons = ref.watch(myMotivationsProvider).value;
    final badges = ref.watch(myBadgesProvider).value;
    final health = ref.watch(healthStateProvider).value;
    final hasDonation = ref.watch(twintPhoneProvider).value != null;
    final isPrivate = _pending[_Setting.isPrivate] ?? profile?.isPrivate ?? false;

    ValueChanged<bool>? onChanged(_Setting setting) =>
        profile == null || _pending.containsKey(setting) ? null : (v) => _toggle(setting, v);
    String names(Iterable<String>? list) =>
        list == null || list.isEmpty ? l10n.profileNone : list.join(', ');

    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(
            onPressed: () => context.push(Routes.editProfile),
            child: Text(l10n.commonEdit),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 4, AppTheme.gutter, 32),
        children: [
          Row(
            children: [
              InitialAvatar(name: profile?.username ?? '', isMe: true, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(profile?.username ?? '', style: text.headlineMedium),
                    ),
                    if (level != null)
                      Text(
                        l10n.profileLevel(level.level, level.xpLeft, level.level + 1),
                        style: text.bodyMedium?.copyWith(color: c.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: level?.ratio ?? 0,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          GroupLabel(l10n.profileTrackingSection),
          LinkRow(
            label: l10n.profileAddictions,
            value: names(addictions?.map((a) => a.label)),
            onTap: () => context.push(Routes.addictions),
          ),
          LinkRow(
            label: l10n.profileHabits,
            value: names(habits?.map((h) => habitName(l10n, h))),
            onTap: () => context.push(Routes.habits),
          ),
          LinkRow(
            label: l10n.profileReasons,
            value: reasons == null || reasons.isEmpty ? l10n.profileNone : '${reasons.length}',
            onTap: () => context.push(Routes.reasons),
          ),
          LinkRow(
            label: l10n.badgesTitle,
            value: badges == null
                ? null
                : l10n.badgesCount(badges.length, BadgeKey.shown(badges).length),
            onTap: () => context.push(Routes.badges),
          ),
          GroupLabel(l10n.profileSettingsSection),
          SwitchRow(
            label: l10n.profilePrivateToggle,
            detail: isPrivate ? l10n.profilePrivateOn : l10n.profilePrivateOff,
            value: isPrivate,
            onChanged: onChanged(_Setting.isPrivate),
          ),
          SwitchRow(
            label: l10n.notifyRemindersToggle,
            detail: l10n.notifyRemindersHint(ReminderHours.pledge, ReminderHours.quests),
            value: _pending[_Setting.notifyReminders] ?? profile?.notifyReminders ?? true,
            onChanged: onChanged(_Setting.notifyReminders),
          ),
          if (health != null && health.availability != HealthAvailability.unsupported)
            LinkRow(
              label: l10n.healthTitle,
              detail: l10n.healthBody,
              value: health.hasAccess
                  ? l10n.healthConnected
                  : health.availability == HealthAvailability.available
                  ? l10n.healthConnect
                  : l10n.healthInstall,
              onTap: health.hasAccess ? null : () => _connectHealth(health),
            ),
          LinkRow(
            label: l10n.appearanceTitle,
            value: l10n.appearanceMode(ref.watch(themeModeControllerProvider).name),
            onTap: () => showAppearanceSheet(context),
          ),
          if (hasDonation)
            LinkRow(label: l10n.donateTitle, onTap: () => showDonationSheet(context)),
          LinkRow(label: l10n.accountTitle, onTap: () => context.push(Routes.account)),
        ],
      ),
    );
  }
}
