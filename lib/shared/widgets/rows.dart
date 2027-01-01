import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// List row between hairlines: a label, its current value, and a chevron when
/// it leads somewhere.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.label,
    this.value,
    this.detail,
    this.leading,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final String label;
  final String? value;

  /// Second line under the label.
  final String? detail;
  final Widget? leading;

  /// Replaces the value and the chevron.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 14)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: text.titleSmall?.copyWith(
                            color: danger ? Theme.of(context).colorScheme.error : null,
                          ),
                        ),
                        if (detail != null) Text(detail!, style: text.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (trailing != null)
                    trailing!
                  else ...[
                    if (value != null)
                      // As wide as it needs, up to half of the line.
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
                        child: Text(
                          value!,
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: c.muted,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    if (onTap != null) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.chevron_right, size: 22, color: c.ink),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Row with a switch; the whole row toggles it.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.detail,
    this.leading,
  });

  final String label;
  final String? detail;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: LinkRow(
      label: label,
      detail: detail,
      leading: leading,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      trailing: Switch(value: value, onChanged: onChanged),
    ),
  );
}

/// Quiet title above a group of rows.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colors.muted),
    ),
  );
}

/// One choice among a few, as equal buttons side by side.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Three per line at most; a lone option keeps its natural half width.
      final perLine = options.length <= 3 ? options.length : 2;
      final columns = perLine < 2 ? 2 : perLine;
      final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (value, label) in options)
            SizedBox(
              width: width,
              child: _Choice(
                label: label,
                selected: value == selected,
                onTap: onSelected == null ? null : () => onSelected!(value),
              ),
            ),
        ],
      );
    },
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.ink : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? c.ink : c.hollow, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? c.onInk : c.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable pill, for filters and multiple choices.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, required this.selected, this.mark, this.onTap});

  final String label;
  final bool selected;

  /// Small data mark before the label.
  final Widget? mark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = selected && mark == null;
    return Semantics(
      button: true,
      selected: selected,
      child: Opacity(
        opacity: onTap == null || (mark != null && !selected) ? 0.45 : 1,
        child: Material(
          color: filled ? c.ink : Colors.transparent,
          shape: StadiumBorder(side: BorderSide(color: filled ? c.ink : c.hollow, width: 1.5)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (mark != null) ...[mark!, const SizedBox(width: 8)],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: filled ? c.onInk : c.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
