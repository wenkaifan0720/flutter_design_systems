// Sheets that rise over a page: the action sheet (a short list of what can be done to one thing, and Cancel) and the
// side sheet (a panel from the window's edge, on ui_core's side-sheet route).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'helpers/panel.dart';
import 'localizations.dart';
import 'raised.dart';
import 'theme.dart';
import 'helpers/slot.dart';
import 'helpers/icon_slot.dart';

/// One choice of a [NeumorphicActionSheet]: its [value], its words, a glyph, whether it destroys something.
@immutable
class NeumorphicActionSheetAction<T> {
  /// A choice returning [value], named [label].
  const NeumorphicActionSheetAction(
    this.value, {
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
  });

  /// What choosing it returns.
  final T value;

  /// Its words.
  final Widget label;

  /// A glyph before its words.
  final Widget? icon;

  /// Whether it destroys something: a warning mark after its words, and it stands last before Cancel.
  final bool destructive;

  /// Whether it can be chosen now.
  final bool enabled;
}

/// What can be done to one thing, as a raised panel from the foot of the screen: an optional heading and line, a
/// row per action (pressed in where the pointer or the keyboard is, as the look's menus are), and Cancel on its own
/// slab beneath. Show it with [showNeumorphicActionSheet].
///
/// ```dart
/// NeumorphicActionSheet<String>(title: Text('This booking'), actions: const [NeumorphicActionSheetAction('move', label: Text('Move it')), NeumorphicActionSheetAction('cancel', label: Text('Cancel it'), destructive: true)], onSelected: act)
/// ```
class NeumorphicActionSheet<T> extends StatelessWidget {
  /// An action sheet of [actions].
  const NeumorphicActionSheet({
    super.key,
    required this.actions,
    required this.onSelected,
    this.title,
    this.message,
    this.onCancel,
    this.cancelLabel,
    this.style,
  });

  /// The choices, in order.
  final List<NeumorphicActionSheetAction<T>> actions;

  /// Called with the chosen action's value.
  final ValueChanged<T> onSelected;

  /// A heading: what the actions act on.
  final Widget? title;

  /// A line more under the heading.
  final Widget? message;

  /// Called by Cancel; null: no Cancel.
  final VoidCallback? onCancel;

  /// Cancel's words; null: the localized Cancel.
  final Widget? cancelLabel;

  /// The panels' own style, before the menu theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final words = NeumorphicLocalizations.of(context);
    Widget row(
      Widget label, {
      required VoidCallback? onPressed,
      Widget? icon,
      bool danger = false,
    }) => RawButton(
      onPressed: onPressed,
      semanticLabel: neumorphicWordsOf(label),
      excludeSemantics: true,
      builder: (context, states, _) => NeumorphicPanelRow(
        label: label,
        states: states,
        icon: icon,
        danger: danger,
        style: style,
      ),
    );
    // In place it starts on its column's edge and keeps the width it has raised (560); raised, the route keeps it off
    // the screen's edges.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeumorphicPanel(
                style: style,
                semanticLabel: neumorphicWordsOf(title),
                maxHeight: MediaQuery.sizeOf(context).height * .6,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null || message != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                          child: Column(
                            children: [
                              if (title != null)
                                Semantics(
                                  header: true,
                                  child: neumorphicText(
                                    title!,
                                    textAlign: TextAlign.center,
                                    style: t.textTheme.caption.copyWith(
                                      color: c.inkSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              if (message != null)
                                neumorphicText(
                                  message!,
                                  textAlign: TextAlign.center,
                                  style: t.textTheme.micro.copyWith(
                                    color: c.inkTertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      for (final a in actions)
                        row(
                          a.label,
                          icon: a.icon,
                          danger: a.destructive,
                          onPressed: a.enabled
                              ? () => onSelected(a.value)
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(height: 10),
                NeumorphicPanel(
                  style: style,
                  child: row(
                    cancelLabel ?? Text(words.cancel),
                    onPressed: onCancel,
                    icon: neumorphicGlyph(context, RawGlyph.close),
                  ),
                ),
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
      ..add(
        IterableProperty<NeumorphicActionSheetAction<T>>('actions', actions),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        DiagnosticsProperty<Widget>(
          'cancelLabel',
          cancelLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Raises a [NeumorphicActionSheet] from the foot of the screen and returns the chosen action's value, or null when
/// it is cancelled or dismissed. Back, Escape and a tap on the scrim cancel it.
///
/// ```dart
/// final choice = await showNeumorphicActionSheet<String>(context, title: 'This booking', actions: actions);
/// ```
Future<T?> showNeumorphicActionSheet<T>(
  BuildContext context, {
  required List<NeumorphicActionSheetAction<T>> actions,
  String? title,
  String? message,
  String? cancelLabel,
  bool useRootNavigator = true,
}) => showNeumorphicBottomSheet<T>(
  context,
  useRootNavigator: useRootNavigator,
  builder: (context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
    child: NeumorphicActionSheet<T>(
      actions: actions,
      title: neumorphicTextOf(title),
      message: neumorphicTextOf(message),
      cancelLabel: neumorphicTextOf(cancelLabel),
      onSelected: (value) => Navigator.of(context).pop(value),
      onCancel: () => Navigator.of(context).pop(),
    ),
  ),
);
