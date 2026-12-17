import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/moulding.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import '../material/merge.dart';

enum _Kind { standard, primary, text }

/// A button moulded in clear plastic: a press shows as interference rings
/// round the finger, which relax as it lifts.
///
/// [PolariscopeButton.primary] prints the screen's main action in ink on the
/// plastic; [PolariscopeButton.text] is plastic with no moulding stress,
/// seen only when touched.
///
/// ```dart
/// PolariscopeButton(onPressed: save, child: const Text('Save'))
/// ```
///
/// {@category Actions}
class PolariscopeButton extends StatelessWidget {
  /// A plastic key: most of a screen's actions.
  const PolariscopeButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.merge,
  }) : _kind = _Kind.standard;

  /// A key with its face printed in the key ink: the screen's main action.
  /// With [isDestructiveAction], printed in the danger ink.
  const PolariscopeButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.merge,
  }) : _kind = _Kind.primary;

  /// Words on plastic with no moulding stress: the least of a screen's
  /// actions.
  const PolariscopeButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.merge,
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// What a press does; null disables the button.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// The label, usually a [Text].
  final Widget child;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// A smaller key, 32 high, for dense rows.
  final bool small;

  /// The button's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// What a screen reader hears in place of the label.
  final String? semanticLabel;

  /// Its states, for a caller that drives or reads them.
  final WidgetStatesController? statesController;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    onLongPress: onLongPress,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    statesController: statesController,
    builder: (context, states, _) => _ButtonBody(
      kind: _kind,
      states: states,
      icon: icon,
      destructive: isDestructiveAction,
      small: small,
      merge: merge,
      child: child,
    ),
  );
}

class _ButtonBody extends StatelessWidget {
  const _ButtonBody({
    required this.kind,
    required this.states,
    required this.icon,
    required this.destructive,
    required this.small,
    required this.merge,
    required this.child,
  });

  final _Kind kind;
  final Set<WidgetState> states;
  final Widget? icon;
  final bool destructive;
  final bool small;
  final PolariscopeMerge? merge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final disabled = disabledIn(states);
    final radius = kind == _Kind.text || small
        ? theme.shapes.small
        : theme.shapes.control;
    final printed = kind == _Kind.primary && !disabled
        ? (destructive ? c.danger : c.key)
        : null;
    final ink = disabled
        ? c.annealedInk
        : printed != null
        ? (destructive ? c.onDanger : c.onKey)
        : destructive
        ? c.danger
        : c.ink;
    final ground = disabled ? c.annealed : groundOf(context);
    final label = theme.textTheme.label.copyWith(
      color: ink,
      fontSize: small ? 14 : null,
      fontVariations: const [FontVariation.weight(580)],
    );
    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          IconTheme.merge(
            data: IconThemeData(color: ink, size: small ? 18 : 20),
            child: icon!,
          ),
          const Gap(8),
        ],
        Flexible(child: relieved(child, label, maxLines: 1)),
      ],
    );
    content = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: small ? 32 : 40,
        minWidth: small ? 32 : 40,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kind == _Kind.text || small ? 12 : 18,
          vertical: 6,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: content),
      ),
    );
    if (printed != null) {
      content = Relief(ground: printed, printed: true, child: content);
    }
    return Moulding(
      kind: PolariscopeButton,
      merge: merge,
      mould: Mould(
        ground: ground,
        radius: radius,
        residual: kind == _Kind.text ? 0 : 1,
        annealed: disabled,
        // A text key is clear at rest: drawn under a load (a resting mouse's
        // too) or the focus tint.
        clear: kind == _Kind.text && !disabled,
        print: printed == null
            ? null
            : MouldPrint(color: printed, keepsHue: destructive),
      ),
      pressed: pressedIn(states),
      focused: focusedIn(states),
      enabled: !disabled,
      child: content,
    );
  }
}

/// A round plastic key holding an icon.
///
/// With [selected], it is a toggle: its face is printed while on.
///
/// {@category Actions}
class PolariscopeIconButton extends StatelessWidget {
  /// A key showing [icon], heard as [semanticLabel].
  const PolariscopeIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.small = false,
    this.flat = false,
    this.focusNode,
    this.autofocus = false,
    this.merge,
  });

  /// The icon.
  final Widget icon;

  /// What a screen reader hears.
  final String semanticLabel;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// For a toggle: whether it is on. Null: not a toggle.
  final bool? selected;

  /// 32 across rather than 40.
  final bool small;

  /// No moulding stress at rest (in a toolbar, a toast).
  final bool flat;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    semanticLabel: semanticLabel,
    semanticSelected: selected,
    selected: selected ?? false,
    builder: (context, states, _) {
      final theme = PolariscopeTheme.of(context);
      final c = theme.colors;
      final disabled = disabledIn(states);
      final on = selected ?? false;
      final size = small ? 32.0 : 40.0;
      final ink = disabled ? c.annealedInk : (on ? c.onKey : c.ink);
      Widget glyph = Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: ink,
            size: small ? 18 : 20,
            applyTextScaling: false,
          ),
          // A letter for a glyph (a toolbar's B) keeps a halo of the
          // plastic, as words do, readable over a press's rings.
          child: icon is Text
              ? relieved(
                  icon,
                  DefaultTextStyle.of(context).style.copyWith(color: ink),
                )
              : icon,
        ),
      );
      final printed = on && !disabled;
      if (printed) glyph = Relief(ground: c.key, printed: true, child: glyph);
      final key = SizedBox.square(
        dimension: size,
        child: Moulding(
          kind: PolariscopeIconButton,
          merge: merge,
          mould: Mould(
            // A flat key turned off stays as bare as it was on: only its
            // ink anneals (a calendar's first month, a toolbar's undo).
            ground: disabled && !flat ? c.annealed : groundOf(context),
            radius: size / 2,
            residual: flat ? 0 : 1,
            // Annealed plastic shows its edge; a flat key has none to show.
            annealed: disabled && !flat,
            // A flat key is clear at rest: drawn under a load or the focus
            // tint. Printed, its ink shows always.
            clear: flat && !printed,
            print: printed ? MouldPrint(color: c.key) : null,
          ),
          pressed: pressedIn(states),
          focused: focusedIn(states),
          enabled: !disabled,
          child: glyph,
        ),
      );
      return key;
    },
  );
}
