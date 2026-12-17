/// Appliance's menu rows: [ApplianceMenuRow], the row every open list of
/// actions paints (a split key's menu, a context menu, a menu bar's menus,
/// the command palette).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/control_light.dart';
import 'shared/corners.dart';
import 'material.dart';
import 'shared/slot.dart';
import 'theme.dart';

/// One row of an open menu, painted for its [states]. A command is a key:
/// under the pointer or the keys its legend lights and its row is backlit,
/// and it sinks into the plate only while held. A choice (a [selected] row) the pointer or the keys
/// are on sits down as a pressed key, as a select's highlighted row does, so every
/// list of options in a form marks its highlighted row one way.
/// [selected] lights its lamp at the row's end. A row that does nothing stands
/// greyed.
///
/// It paints; the menu that holds it presses, focuses and closes.
///
/// ```dart
/// ApplianceMenuRow(label: const Text('Rename'), states: const {WidgetState.hovered})
/// ```
class ApplianceMenuRow extends StatelessWidget {
  /// A row reading [label] in [states].
  const ApplianceMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.enabled = true,
    this.selected,
    this.isDestructiveAction = false,
    this.leading,
    this.trailing,
    this.style,
  });

  /// The text: a [Text] in the row's print, cap-centred on one line, or any
  /// widget as given.
  final Widget label;

  /// Its states (hovered, focused, pressed, disabled).
  final Set<WidgetState> states;

  /// Whether it does anything.
  final bool enabled;

  /// For a choice: whether it is the one chosen (its lamp lit); null for an
  /// action, which has no lamp.
  final bool? selected;

  /// Whether the action destroys something: printed in the danger colour.
  final bool isDestructiveAction;

  /// A glyph before the text.
  final Widget? leading;

  /// What stands at the row's end (a shortcut's key caps).
  final Widget? trailing;

  /// Its style, over [ApplianceThemeData.menuStyle]: fill, foreground, textStyle.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final on = enabled && !states.contains(WidgetState.disabled);
    final choice = selected != null;
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered);
    final down =
        on && (states.contains(WidgetState.pressed) || (choice && lit));
    // In an open menu the pointer moves the highlighted row as the keys do,
    // so a command lights the same under either.
    final lamp = on && !choice && lit
        ? applianceControlLight(const {WidgetState.focused})
        : 0.0;
    final row = RawStyleOf([style, theme.menuStyle], states);
    final words =
        row.foregroundColor ??
        (!on
            ? c.textDisabled
            : isDestructiveAction
            ? c.danger
            : c.text);
    // A lit command's row is backlit in the lamp's colour, faintly, behind
    // its lit legend.
    final backlight = c.signal.withValues(alpha: down ? 0 : lamp * 0.16);
    final face = ApplianceSurfaceDecoration(
      top: down ? c.keyDownTop : backlight,
      bottom: down ? c.keyDownBottom : backlight,
      lift: down ? -0.6 : 0,
      travel: down ? 0.6 : 0,
      radius: BorderRadius.circular(
        theme.radiusTrough - ApplianceSpacing.tight,
      ),
      foreground: words,
    );
    return ConstrainedBox(
      constraints: row.boxOf(BoxConstraints(minHeight: theme.controlHeight)),
      child: AnimatedApplianceSurface(
        // In a menu's plate, concentric with the plate's corners. The menu
        // style dresses the row where it gives it a fill; else only the
        // row's own style does.
        decoration: applianceNestedDecoration(
          context,
          ApplianceNested.menuRow,
          row.backgroundColor == null ? RawStyleOf(const [], states) : row,
          face,
          own: style,
          states: states,
          kind: ApplianceMenuRow,
        ),
        child: Padding(
          padding:
              row.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: ApplianceSpacing.medium),
          child: Row(
            children: [
              if (leading != null) ...[
                // The glyph grows with the words beside it.
                IconTheme.merge(
                  data: IconThemeData(
                    size: MediaQuery.textScalerOf(context)
                        .scale(row.iconSize ?? 18),
                    color: words,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: ApplianceSpacing.medium),
              ],
              Expanded(
                child: applianceSlot(
                  label,
                  row.text(
                    theme.textTheme.body.copyWith(
                      color: words,
                      decoration: lamp > 0 ? TextDecoration.underline : null,
                      decorationColor: c.signal.withValues(alpha: lamp),
                      decorationThickness: 1.5,
                      fontWeight: selected ?? false
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  (words, style) => RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
                    child: Text(
                      words,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: ApplianceSpacing.medium),
                DefaultTextStyle.merge(
                  style: theme.textTheme.secondary.copyWith(
                    color: on ? c.textMuted : c.textDisabled,
                  ),
                  child: trailing!,
                ),
              ],
              if (selected != null) ...[
                const SizedBox(width: ApplianceSpacing.medium),
                ApplianceControlLamp(lit: selected!, states: states),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}
