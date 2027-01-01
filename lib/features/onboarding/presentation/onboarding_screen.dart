import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/session/session_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/button_spinner.dart';
import '../../../shared/widgets/rows.dart';
import '../../addictions/data/addiction_repository.dart';
import '../../addictions/domain/addiction.dart';
import '../../addictions/domain/addiction_catalog.dart';
import '../../addictions/domain/addiction_limits.dart';
import '../../addictions/presentation/widgets/addiction_draft_form.dart';
import '../../addictions/presentation/widgets/addiction_type_label.dart';
import '../../addictions/presentation/widgets/addiction_type_picker.dart';
import '../../profile/data/motivation_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../quests/data/quest_repository.dart';
import '../../quests/domain/quest.dart';
import '../../quests/domain/quest_catalog.dart';
import '../../quests/presentation/habit_picker.dart';
import '../../quests/presentation/widgets/habit_draft_fields.dart';
import '../domain/profile_rules.dart';

enum _UsernameStatus { unknown, checking, available, taken }

/// Name, addictions, daily habits, then privacy and reasons.
const _stepCount = 4;

/// Suggested on first launch: sport is what the calendar follows.
const _suggestedQuests = [QuestType.sport, QuestType.sleep];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _usernameController = TextEditingController();
  final _profileFormKey = GlobalKey<FormState>();
  final _addictionsFormKey = GlobalKey<FormState>();
  final _questsFormKey = GlobalKey<FormState>();

  int _step = 0;
  _UsernameStatus _usernameStatus = _UsernameStatus.unknown;
  Timer? _debounce;
  final _drafts = <AddictionType, AddictionDraft>{};
  final _quests = <QuestType, QuestDraft>{
    for (final type in _suggestedQuests) type: QuestCatalog.draftFor(type),
  };
  bool _isPrivate = false;
  final _motivations = <TextEditingController>[TextEditingController()];
  bool _busy = false;
  // Each part is saved once: a retry after a failure never duplicates rows.
  bool _profileCreated = false;
  bool _addictionsCreated = false;
  bool _questsCreated = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController.dispose();
    for (final c in _motivations) {
      c.dispose();
    }
    super.dispose();
  }

  void _goTo(int step) => setState(() {
    _step = step;
    _error = null;
  });

  void _goToQuests() {
    if (_drafts.isEmpty) {
      setState(() => _error = context.l10n.onboardingSelectAtLeastOne);
      return;
    }
    if (!_addictionsFormKey.currentState!.validate()) return;
    _goTo(2);
  }

  void _goToPreferences() {
    if (!_questsFormKey.currentState!.validate()) return;
    _goTo(3);
  }

  void _toggleQuest(QuestType type) => setState(() {
    if (_quests.remove(type) == null) _quests[type] = QuestCatalog.draftFor(type);
  });

  void _onUsernameChanged(String value) {
    _debounce?.cancel();
    if (!ProfileRules.isValidUsername(value)) {
      setState(() => _usernameStatus = _UsernameStatus.unknown);
      return;
    }
    setState(() => _usernameStatus = _UsernameStatus.checking);
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      final status = await _checkUsername(value);
      if (mounted && _usernameController.text == value) {
        setState(() => _usernameStatus = status);
      }
    });
  }

  Future<_UsernameStatus> _checkUsername(String value) async {
    try {
      final available = await ref
          .read(profileRepositoryProvider)
          .isUsernameAvailable(value);
      return available ? _UsernameStatus.available : _UsernameStatus.taken;
    } catch (_) {
      return _UsernameStatus.unknown;
    }
  }

  Future<void> _goToAddictions() async {
    if (!_profileFormKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final status = await _checkUsername(_usernameController.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _usernameStatus = status;
      if (status != _UsernameStatus.taken) {
        _step = 1;
        _error = null;
      }
    });
    _profileFormKey.currentState!.validate();
  }

  void _toggle(AddictionType type) => setState(() {
    if (_drafts.remove(type) == null) _drafts[type] = AddictionCatalog.draftFor(type);
    _error = null;
  });

  Future<void> _finish() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final userId = await ref.read(authStateProvider.future);
      if (userId == null) return;
      if (!_profileCreated) {
        await ref
            .read(profileRepositoryProvider)
            .createProfile(
              userId: userId,
              username: _usernameController.text,
              isPrivate: _isPrivate,
            );
        _profileCreated = true;
      }
      if (!_addictionsCreated) {
        await ref
            .read(addictionRepositoryProvider)
            .createAll(_drafts.values.toList());
        _addictionsCreated = true;
      }
      if (!_questsCreated) {
        await ref
            .read(questRepositoryProvider)
            .createAll(_quests.values.toList());
        _questsCreated = true;
      }
      await ref
          .read(motivationRepositoryProvider)
          .addAll([for (final c in _motivations) c.text]);
      // Refreshing the profile moves the router on to the home screen.
      ref.invalidate(currentProfileProvider);
    } catch (error) {
      if (!mounted) return;
      final usernameIssue =
          !_profileCreated &&
          const {
            'unique_violation',
            'check_violation',
          }.contains(errorCode(error));
      setState(() {
        _error = errorMessage(l10n, error);
        if (usernameIssue) {
          _step = 0;
          _usernameStatus = _UsernameStatus.taken;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _goTo(_step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: _step > 0
              ? BackButton(onPressed: _busy ? null : () => _goTo(_step - 1))
              : null,
          titleSpacing: _step > 0 ? 0 : AppTheme.gutter,
          title: Text(
            l10n.onboardingStep(_step + 1, _stepCount),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colors.muted),
          ),
        ),
        body: SafeArea(
          child: switch (_step) {
            0 => _buildProfileStep(l10n),
            1 => _buildAddictionsStep(l10n),
            2 => _buildHabitsStep(l10n),
            _ => _buildPreferencesStep(l10n),
          },
        ),
      ),
    );
  }

  /// Same layout for every step: title, explanation, content, then a button
  /// that stays at the bottom.
  Widget _page({
    required String step,
    required String title,
    required String subtitle,
    required List<Widget> children,
    required VoidCallback? onContinue,
    required String action,
    GlobalKey<FormState>? formKey,
  }) {
    final text = Theme.of(context).textTheme;
    final page = Column(
      children: [
        Expanded(
          // Not lazy: fields scrolled out of sight must still be validated.
          child: SingleChildScrollView(
            key: ValueKey(step),
            padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(title, style: text.headlineLarge)),
                const SizedBox(height: 8),
                Text(subtitle, style: text.bodyMedium?.copyWith(color: context.colors.muted)),
                const SizedBox(height: 22),
                ...children,
                FormError(_error),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 16),
          child: FilledButton(
            onPressed: _busy ? null : onContinue,
            child: _busy ? const ButtonSpinner() : Text(action),
          ),
        ),
      ],
    );
    return formKey == null ? page : Form(key: formKey, child: page);
  }

  Widget _buildProfileStep(AppLocalizations l10n) {
    final c = context.colors;
    final suffix = switch (_usernameStatus) {
      _UsernameStatus.checking => const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      _UsernameStatus.available => Icon(Icons.check, color: c.ink),
      _UsernameStatus.taken => Icon(Icons.close, color: Theme.of(context).colorScheme.error),
      _UsernameStatus.unknown => null,
    };
    return _page(
      step: 'profile-step',
      formKey: _profileFormKey,
      title: l10n.onboardingProfileTitle,
      subtitle: l10n.onboardingProfileSubtitle,
      onContinue: _goToAddictions,
      action: l10n.commonContinue,
      children: [
        TextFormField(
          controller: _usernameController,
          maxLength: 20,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.onboardingUsernameLabel,
            helperText: _usernameStatus == _UsernameStatus.available
                ? l10n.onboardingUsernameAvailable
                : l10n.errorUsernameInvalid,
            counterText: '',
            suffixIcon: suffix,
          ),
          validator: (value) {
            if (!ProfileRules.isValidUsername(value ?? '')) return l10n.errorUsernameInvalid;
            if (_usernameStatus == _UsernameStatus.taken) return l10n.errorUsernameTaken;
            return null;
          },
          onChanged: _onUsernameChanged,
        ),
      ],
    );
  }

  Widget _buildAddictionsStep(AppLocalizations l10n) => _page(
    step: 'addictions-step',
    formKey: _addictionsFormKey,
    title: l10n.onboardingAddictionsTitle,
    subtitle: l10n.onboardingAddictionsSubtitle,
    onContinue: _goToQuests,
    action: l10n.commonContinue,
    children: [
      AddictionTypePicker(
        isSelected: _drafts.containsKey,
        // The others are disabled once the cap is reached.
        isEnabled: (type) =>
            !_busy &&
            (_drafts.containsKey(type) || AddictionLimits.canAdd(_drafts.keys, type)),
        onTap: _toggle,
      ),
      for (final entry in _drafts.entries) ...[
        const SizedBox(height: 28),
        Text(
          addictionTypeLabel(l10n, entry.key),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        AddictionDraftForm(
          key: ValueKey(entry.key),
          draft: entry.value,
          onChanged: (draft) => setState(() => _drafts[entry.key] = draft),
        ),
      ],
    ],
  );

  Widget _buildHabitsStep(AppLocalizations l10n) => _page(
    step: 'habits-step',
    formKey: _questsFormKey,
    title: l10n.onboardingHabitsTitle,
    subtitle: l10n.onboardingHabitsSubtitle,
    onContinue: _goToPreferences,
    action: l10n.commonContinue,
    children: [
      HabitPicker(
        isSelected: _quests.containsKey,
        isEnabled: (type) =>
            !_busy && (_quests.containsKey(type) || _quests.length < QuestLimits.maxActive),
        onTap: _toggleQuest,
      ),
      const SizedBox(height: 28),
      for (final entry in _quests.entries)
        HabitDraftFields(
          key: ValueKey(entry.key),
          draft: entry.value,
          onChanged: (draft) => _quests[entry.key] = draft,
        ),
    ],
  );

  Widget _buildPreferencesStep(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return _page(
      step: 'preferences-step',
      title: l10n.onboardingPrefsTitle,
      subtitle: l10n.onboardingPrefsSubtitle,
      onContinue: _finish,
      action: l10n.onboardingFinish,
      children: [
        SwitchRow(
          label: l10n.profilePrivateToggle,
          detail: _isPrivate ? l10n.profilePrivateOn : l10n.profilePrivateOff,
          value: _isPrivate,
          onChanged: _busy ? null : (v) => setState(() => _isPrivate = v),
        ),
        const SizedBox(height: 28),
        Text(l10n.profileReasons, style: text.titleLarge),
        const SizedBox(height: 4),
        Text(l10n.reasonsHint, style: text.bodySmall),
        const SizedBox(height: 14),
        for (final (index, controller) in _motivations.indexed) ...[
          TextField(
            controller: controller,
            enabled: !_busy,
            maxLength: 140,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: index == 0 ? l10n.reasonsExample : null,
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_motivations.length < maxMotivations)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() => _motivations.add(TextEditingController())),
              child: Text(l10n.reasonsAdd),
            ),
          ),
      ],
    );
  }
}
