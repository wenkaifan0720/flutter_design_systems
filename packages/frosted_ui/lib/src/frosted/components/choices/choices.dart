import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../localizations.dart';
import '../../parts/cap.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/ink_on.dart';
import '../../parts/one_choice.dart';
import '../../parts/shared_words.dart';
import '../../parts/styled.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../entry/entry.dart' show FrostedFormField;
import '../forms/forms.dart' show FrostedSelectOption;
import '../marks/marks.dart' show FrostedCheckbox;
import '../pressable/pressable.dart';
import '../progress/progress.dart';
import '../../parts/words.dart';

/// An option of a [FrostedRadioGroup], with a [label] and perhaps a [note]
/// below it. It works only in a group.
///
/// ```dart
/// FrostedRadioGroup<String>(labelText: 'Plan', value: plan, onChanged: setPlan, options: const [FrostedRadio('free', Text('Free')), FrostedRadio('pro', Text('Pro'), note: Text('Billed yearly'))])
/// ```
class FrostedRadio<T> extends StatelessWidget {
  /// An option with a [label].
  const FrostedRadio(
    this.value,
    this.label, {
    this.note,
    this.suffix,
    this.enabled = true,
    this.style,
    super.key,
  });

  /// The value that it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// A text below the label.
  final Widget? note;

  /// What is directly after the label, such as the colours of a palette. A
  /// screen reader doesn't read it.
  final Widget? suffix;

  /// Whether it can be selected.
  final bool enabled;

  /// Its style, over [FrostedComponentThemes.radio], also in the state
  /// `selected`.
  ///
  /// `foregroundColor` is the dot, and `fixedSize` the size of the button. The
  /// row stays at least 40 high.
  ///
  /// ```dart
  /// FrostedRadio(
  ///   'card',
  ///   Text('Card'),
  ///   style: const FrostedStyle(
  ///     sideColor: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor` and `iconSize`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final slot = _RadioSlot.of<T>(context);
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    final layers = FrostedStyleLayers(
      style,
      t.components.radio,
      const <WidgetState>{},
      t,
    );
    const look = Size.square(_radioMark);
    final box = layers.sizeConstraints?.constrain(look) ?? look;
    final d = box.shortestSide;
    // An option that cannot be chosen, or one of a group that takes no
    // choice: its bead is an opening that takes no input.
    final live = enabled && slot.takesChoice;
    Widget draw(Set<WidgetState> states, bool on) {
      final s = layers.at(states);
      final shape = s.cut(FrostedCorners.full, alwaysRound: true);
      final fill = s.fill;
      final side = s.side;
      // The opening is a small bead of glass in a field's language: a well a
      // step deeper than the glass it stands on, shaded along its top inside
      // edge, its rim the lit hairline in light mode and the dark glass's rim
      // in dark mode, never a dark line. Chosen, the bead takes a little more
      // frost and a dot is printed at its centre in the words' ink. The
      // keyboard's focus lights its rim, and in light mode it rises.
      final mark = SizedBox.fromSize(
        size: box,
        child: FrostedGlass(
          material: fill == null
              ? frostedOpeningMaterial(t, FrostedMaterial.well, enabled: live)
              : FrostedMaterial.paint,
          radius: BorderRadius.circular(
            FrostedStyleLayers.radiusOf(shape, d, d / 2),
          ),
          shape: shape,
          color: fill ?? (on ? null : frostedOpening(t, enabled: live)),
          overlayColor: on ? t.glass.tint : null,
          edge: side?.color,
          edges: side == null
              ? const EdgeInsets.all(FrostedChromeMetrics.outline)
              : EdgeInsets.all(side.width),
          ring: side != null
              ? null
              : s.edge ?? frostedLitEdge(t, t.controlEdge),
          shadows: s.lift(const <BoxShadow>[]),
          child: Center(
            child: AnimatedScale(
              scale: on ? 1 : 0,
              duration: motion.fast,
              curve: motion.curve,
              child: SizedBox.square(
                dimension: _radioDot * d / _radioMark,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    // A wrong group's chosen dot is printed in the over ink, as a
                    // wrong check's mark is.
                    color:
                        s.foreground ??
                        (slot.error
                            ? t.colorScheme.over
                            : fill == null
                            ? t.colorScheme.textPrimary
                            : frostedCheckOn(t, fill)),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Widget row = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: FrostedBreakpoints.hitTargetOf(context),
        ),
        child: Row(
          spacing: FrostedSpacing.s12,
          children: [
            mark,
            // The words keep to their own width, so what follows them stands
            // beside them.
            Flexible(
              child: Padding(
                padding:
                    s.paddingIn(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: FrostedSpacing.s8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    frostedText(
                      context,
                      label,
                      t.textTheme.titleMedium.merge(s.textStyle),
                      cap: true,
                    ),
                    if (note case final note?)
                      frostedText(context, note, t.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            ?suffix,
          ],
        ),
      );
      row = FrostedDim(off: !live, child: row);
      return row;
    }

    // One of Flutter's radios in the group's RadioGroup: the RawRadio takes
    // the focus, the press, the group's keys and the radio's semantics (one
    // of a group, checked or not), and draws the row as a FrostedPressable
    // draws its face, from the radio's states.
    return MergeSemantics(
      child: RawRadioButton<T>(
        value: value,
        mouseCursor: _radioCursor,
        focusNode: slot.node,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: enabled && slot.takesChoice,
        // RawRadio shows a hover only while Flutter's highlight mode is
        // traditional; the row shows one wherever a pointer rests on it, as
        // before.
        builder: (context, radio, radioStates) => FrostedPointerHover(
          builder: (context, hovered) {
            final states = <WidgetState>{
              ...radioStates,
              if (hovered && radio.isInteractive) WidgetState.hovered,
              if (radio.downPosition != null) WidgetState.pressed,
            };
            return RawValueSemantics(
              label: frostedPlainText(label),
              value: frostedPlainText(note),
              validationResult: slot.error
                  ? SemanticsValidationResult.invalid
                  : SemanticsValidationResult.none,
              child: ExcludeSemantics(
                // The whole row takes the press, its gaps too.
                child: MetaData(
                  behavior: HitTestBehavior.opaque,
                  child: frostedPressableSurface(
                    context,
                    states,
                    draw(states, radio.value ?? false),
                    radius: t.corner(RawCorner.medium, FrostedCorners.r12),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(FlagProperty('suffix', value: suffix != null, ifTrue: 'suffix'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// A radio's mark and its dot, at the look's size.
const double _radioMark = 22;
const double _radioDot = 10;

// The pointer over a radio: a click while it can be chosen, else the one
// round it.
final WidgetStateProperty<MouseCursor> _radioCursor =
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? MouseCursor.defer
          : SystemMouseCursors.click,
    );

// What a FrostedRadioGroup hands one FrostedRadio: its focus node, kept while
// the option stays, and whether the group takes a choice.
class _RadioSlot<T> extends StatefulWidget {
  const _RadioSlot({
    required this.takesChoice,
    required this.child,
    this.error = false,
    super.key,
  });

  final bool takesChoice;

  /// Whether the group has an error.
  final bool error;
  final Widget child;

  static _RadioScope<T> of<T>(BuildContext context) {
    final slot = context.dependOnInheritedWidgetOfExactType<_RadioScope<T>>();
    assert(slot != null, 'A FrostedRadio stands in a FrostedRadioGroup.');
    return slot!;
  }

  @override
  State<_RadioSlot<T>> createState() => _RadioSlotState<T>();
}

class _RadioSlotState<T> extends State<_RadioSlot<T>> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _RadioScope<T>(
    node: _node,
    takesChoice: widget.takesChoice,
    error: widget.error,
    child: widget.child,
  );
}

class _RadioScope<T> extends InheritedWidget {
  const _RadioScope({
    required this.node,
    required this.takesChoice,
    required this.error,
    required super.child,
  });

  final FocusNode node;
  final bool takesChoice;
  final bool error;

  @override
  bool updateShouldNotify(_RadioScope<T> old) =>
      old.node != node || old.takesChoice != takesChoice || old.error != error;
}

/// A group of radio buttons, one below the other, for one [value] of several.
/// Your app keeps the value; with null as [onChanged] the group is disabled.
///
/// It is one Tab stop, and the arrow keys move the selection past disabled
/// options. A screen reader reads [labelText] with the group.
///
/// ```dart
/// FrostedRadioGroup<String>(labelText: 'Delivery', value: speed, onChanged: (v) => setState(() => speed = v), options: const [FrostedRadio('standard', Text('Standard'), note: Text('3 to 5 days')), FrostedRadio('express', Text('Express'), note: Text('Tomorrow'))])
/// ```
class FrostedRadioGroup<T> extends StatelessWidget {
  /// A group with [options], of which [value] is selected.
  const FrostedRadioGroup({
    required this.options,
    this.labelText,
    this.label,
    this.value,
    this.onChanged,
    this.errorText,
    this.error,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The options.
  final List<FrostedRadio<T>> options;

  /// The selected value; null for none.
  final T? value;

  /// Called with the selected value; null disables the group.
  final ValueChanged<T>? onChanged;

  /// The label above the group.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads
  /// [labelText], or the text of a [Text].
  final Widget? label;

  /// The error message below the group; null for none.
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader
  /// reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Its style, over [FrostedComponentThemes.choiceGroup], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.choiceGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final onChanged = this.onChanged;
    // Its own error, or that of a field round it.
    final wrong =
        error != null ||
        errorText != null ||
        RawInputDecorator.isErrorOf(context);
    // A group that takes no choice is drawn off once, as one thing: its
    // label, its options' words and their beads together (FrostedDim).
    return RawErrorAnnouncer(
      errorText: errorText ?? frostedPlainText(error),
      child: Semantics(
        container: true,
        label: labelText ?? frostedPlainText(label),
        explicitChildNodes: true,
        child: FrostedDim(
          off: onChanged == null,
          child: RadioGroup<T>(
            groupValue: value,
            // A group that takes no choice turns each radio off.
            onChanged: (choice) {
              if (choice != null) onChanged?.call(choice);
            },
            child: RawRadioGroupTraversal<T>(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: label != null
                        ? DefaultTextStyle.merge(
                            style: t.textTheme.labelMedium.c(
                              t.colorScheme.textSecondary,
                            ),
                            child: label!,
                          )
                        : Text(
                            labelText!,
                            style: t.textTheme.labelMedium.c(
                              t.colorScheme.textSecondary,
                            ),
                          ),
                  ),
                  const SizedBox(height: FrostedSpacing.s4),
                  for (final option in options)
                    _RadioSlot<T>(
                      key: ObjectKey(option.value),
                      takesChoice: onChanged != null,
                      error: wrong,
                      child: option,
                    ),
                  // What is wrong eases in under the choices.
                  FrostedHintSlot(
                    child: switch (error ??
                        (errorText == null ? null : Text(errorText!))) {
                      final wrong? => FrostedErrorText(child: wrong),
                      null => null,
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedRadio<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A chip with a [label] and perhaps an [icon]: a choice, a filter, an action
/// or an entry.
///
/// With [selected] it can be selected, and then shows a check mark. With
/// [onDeleted] it has a button to remove it. Without [onPressed] it only shows
/// something.
///
/// ```dart
/// FrostedChip(Text('Vegetarian'), selected: veg, onPressed: () => setState(() => veg = !veg))
/// ```
///
/// ```dart
/// FrostedChip(Text('ines@park.studio'), icon: Icon(FrostedGlyphs.email), onDeleted: () => remove(email))
/// ```
class FrostedChip extends StatelessWidget {
  /// A chip with a [label].
  const FrostedChip(
    this.label, {
    this.onPressed,
    this.selected,
    this.onDeleted,
    this.deleteLabel,
    this.icon,
    this.isEnabled = true,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Its label.
  final Widget label;

  /// Called when it is pressed; null for a chip that only shows something.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it is selected; null for a chip that can't be.
  final bool? selected;

  /// Called by its remove button; null leaves the button out.
  final VoidCallback? onDeleted;

  /// What a screen reader reads for the remove button; null reads "Remove" with
  /// the label.
  final String? deleteLabel;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it can be pressed.
  final bool isEnabled;

  /// Its style, over [FrostedComponentThemes.chip], also in the state
  /// `selected`.
  ///
  /// ```dart
  /// FrostedChip(
  ///   Text('Vegetarian'),
  ///   selected: veg,
  ///   onPressed: toggle,
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(8)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    final on = selected ?? false;
    final close = onDeleted;
    final words = FrostedLocalizations.of(context);
    final layers = FrostedStyleLayers(
      style,
      t.components.chip,
      const <WidgetState>{},
      t,
    );
    // Large text grows the pill by its words' extra line, as a button's: at
    // 200% the words would fill a 32 pill to its rim.
    final h = frostedGrownHeight(
      context,
      layers.heightOr(t.controlHeights.atDensity(t.density).small),
      t.textTheme.labelSmall,
    );
    Widget draw(Set<WidgetState> states) {
      final s = layers.at(states);
      final cut = s.cut(FrostedCorners.full);
      final ink =
          s.foreground ??
          (on ? FrostedChosenPlate.foregroundOf(t) : t.colorScheme.textPrimary);
      // Chosen, the chip, a part of its own, turns to thicker, brighter glass
      // raised a little off the row, with a check printed where its glyph
      // stands: never a fill of ink. Unchosen, a choice is an empty opening,
      // its glass a step deeper in light mode, as a segmented track's: the
      // white plate would stand on white glass by its check alone. A tag that
      // is no choice keeps the plain glass.
      final lead = on ? const FrostedGlyph(RawGlyph.check) : icon;
      final fill = s.fill;
      final side = s.side;
      final (edge, edges) = side == null
          ? (s.edge, const EdgeInsets.all(FrostedStrokes.regular))
          : s.edgeOf(null, FrostedStrokes.regular);
      final inset = t.density.padding(
        EdgeInsetsDirectional.only(
          start: FrostedChromeMetrics.filterChipInset + (lead == null ? 2 : 0),
          end: close == null ? FrostedChromeMetrics.filterChipInset + 2 : 4,
        ).resolve(Directionality.of(context)),
      );
      Widget face = AnimatedSwitcher(
        duration: motion.fast,
        child: SizedBox(
          key: ValueKey(on),
          height: h,
          child: FrostedGlass(
            material: FrostedMaterial.pane,
            radius: BorderRadius.circular(
              FrostedStyleLayers.radiusOf(cut, h, h / 2),
            ),
            shape: cut,
            color:
                fill ??
                (on
                    ? FrostedChosenPlate.fillOf(t)
                    : selected == false
                    ? frostedOpening(t, enabled: isEnabled)
                    : null),
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            sheen: on ? FrostedChosenPlate.lightOf(t) : null,
            ring: edge != null ? null : frostedLitEdge(t, t.colorScheme.border),
            shadows: s.lift(
              (on && side == null
                  ? FrostedChosenPlate.shadowsOf(t)
                  : const <BoxShadow>[]),
            ),
            padding: s.padding?.resolve(Directionality.of(context)) ?? inset,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s4,
              children: [
                if (lead case final lead?)
                  IconTheme.merge(
                    data: IconThemeData(size: s.iconSize ?? 14, color: ink),
                    child: lead,
                  ),
                Flexible(
                  child: frostedText(
                    context,
                    label,
                    s.resolveTextStyle(
                      on
                          ? t.textTheme.labelSmall.semibold.c(ink)
                          : t.textTheme.labelSmall.c(ink),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    cap: true,
                  ),
                ),
                // Its node spans the lane the chip stands in, as its tap
                // does.
                if (close != null)
                  FrostedLaneKey(
                    child: FrostedPressable(
                      onPressed: isEnabled ? close : null,
                      semanticLabel:
                          deleteLabel ??
                          '${words.remove} ${frostedPlainText(label) ?? ''}',
                      radius: 12,
                      child: SizedBox.square(
                        dimension: 24,
                        child: FrostedGlyph(
                          RawGlyph.close,
                          size: s.iconSize ?? 14,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      // The check takes room as it comes in: the pill eases to its width.
      // Under Reduce Motion the width cuts (an AnimatedSize of no duration
      // would ask for a second layout from inside its own).
      if (motion.fast > Duration.zero) {
        face = AnimatedSize(
          duration: motion.fast,
          curve: motion.curve,
          alignment: AlignmentDirectional.centerStart,
          child: face,
        );
      }
      face = s.sized(face);
      face = FrostedDim(off: !isEnabled, child: face);
      return face;
    }

    if (onPressed == null) {
      final chip = Semantics(
        label: frostedPlainText(label),
        selected: selected,
        explicitChildNodes: close != null,
        excludeSemantics: close == null,
        child: draw({
          if (!isEnabled) WidgetState.disabled,
          if (on) WidgetState.selected,
        }),
      );
      // Its remove key answers over the touch target's height. A chip turned
      // off (a choice that cannot be made now, as in a group that takes no
      // change) stands in the target a live one does, so turning it off
      // moves nothing round it; a tag that was never a control keeps its
      // own size.
      if (close != null) return FrostedTargetLane(child: chip);
      return isEnabled ? chip : FrostedHitSlop(child: chip);
    }
    final cut = layers.cut(FrostedCorners.full);
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: isEnabled ? onPressed : null,
      semanticLabel: frostedPlainText(label),
      selected: selected,
      excludeChild: close == null,
      radius: FrostedStyleLayers.radiusOf(cut, h, h / 2),
      shape: cut,
      builder: (context, states, _) => draw(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isEnabled',
          value: isEnabled,
          ifFalse: 'isEnabled: false',
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// A rating in stars, whole or with [allowHalf] half ones.
///
/// With [onChanged] a press or a drag sets it, and the arrow keys, Home, End
/// and the digits too. Without it the rating only shows a value. A screen
/// reader reads [semanticLabel] and "3 of 5".
///
/// ```dart
/// FrostedRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
///
/// ```dart
/// FrostedRating(value: 4.5, semanticLabel: 'Average', allowHalf: true, size: 16)
/// ```
class FrostedRating extends StatelessWidget {
  /// A rating of [value] out of [max] stars.
  const FrostedRating({
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.max = 5,
    this.allowHalf = false,
    this.size = 28,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(value >= 0 && value <= max);

  /// The number of stars.
  final double value;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Called with the new rating; null only shows it.
  final ValueChanged<double>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// How many stars there are.
  final int max;

  /// Whether half stars are allowed.
  final bool allowHalf;

  /// The size of a star.
  final double size;

  /// Its style, over [FrostedComponentThemes.rating], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.rating],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final live = onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    String spoken(double v) =>
        words.rating(v == v.roundToDouble() ? v.round() : v, max);
    Widget rating(FocusNode? node) => RawRating(
      value: value,
      onChanged: onChanged,
      readOnly: !live,
      itemCount: max,
      allowHalf: allowHalf,
      focusNode: node,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: spoken,
      itemBuilder: (context, item) => CustomPaint(
        size: Size.square(size),
        painter: _StarPainter(
          fill: item.fill,
          band: t.hues.iris.band,
          // An empty star is glass in a field's language: its body a well's
          // step deeper (its raised tone), its rim the
          // lit hairline in light mode and the dark glass's rim in dark mode.
          body: t.materials.well.raised,
          ring: frostedLitEdge(t, t.controlEdge),
          rtl: rtl,
        ),
      ),
      layoutBuilder: (context, items) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: size * .2,
        children: items,
      ),
    );
    if (!live) return rating(null);
    return _KeyRing(
      focusNode: focusNode,
      radius: FrostedSpacing.s6,
      builder: (node) => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: FrostedBreakpoints.hitTargetOf(context),
        ),
        // At the line's start, as the read-only stars stand, when the page
        // stretches it; as tall as the touch target, never the page.
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: rating(node),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(FlagProperty('allowHalf', value: allowHalf, ifTrue: 'allowHalf'))
      ..add(DoubleProperty('size', size, defaultValue: 28));
  }
}

/// Draws the ring of the keyboard focus round the control of [builder].
class _KeyRing extends StatefulWidget {
  const _KeyRing({
    required this.focusNode,
    required this.radius,
    required this.builder,
  });

  final FocusNode? focusNode;
  final double radius;
  final Widget Function(FocusNode node) builder;

  @override
  State<_KeyRing> createState() => _KeyRingState();
}

class _KeyRingState extends State<_KeyRing> {
  FocusNode? _own;
  late final RawFocusShown _focus;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  void _changed() => _focus.onFocusChange(_node.hasFocus);

  @override
  void initState() {
    super.initState();
    _focus = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _node.addListener(_changed);
  }

  @override
  void didUpdateWidget(_KeyRing old) {
    super.didUpdateWidget(old);
    final was = old.focusNode ?? _own;
    if (!identical(was, _node)) {
      was?.removeListener(_changed);
      _node.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_changed);
    _focus.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedFocusRing(
    shown: _focus.value,
    radius: widget.radius,
    child: widget.builder(_node),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter({
    required this.fill,
    required this.band,
    required this.body,
    required this.ring,
    required this.rtl,
  });

  /// How much of the star is filled, from 0 to 1.
  final double fill;
  final Gradient band;

  /// The background of an empty star and its border.
  final Color body;
  final Color ring;
  final bool rtl;

  static Path _star(Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2;
    final inner = outer * .48;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _star(size);
    final rect = Offset.zero & size;
    if (fill < 1) {
      canvas.drawPath(path, Paint()..color = body);
      canvas.drawPath(
        path,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (fill <= 0) return;
    canvas.save();
    final w = size.width * fill;
    canvas.clipRect(
      rtl
          ? Rect.fromLTWH(size.width - w, 0, w, size.height)
          : Rect.fromLTWH(0, 0, w, size.height),
    );
    canvas.drawPath(path, Paint()..shader = band.createShader(rect));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.fill != fill ||
      old.band != band ||
      old.body != body ||
      old.ring != ring ||
      old.rtl != rtl;
}

/// A file of a [FrostedFileUpload].
@immutable
class FrostedUploadFile {
  /// A file with a [name].
  const FrostedUploadFile(this.name, {this.bytes, this.progress, this.error});

  /// Its name.
  final Widget name;

  /// Its size.
  final int? bytes;

  /// How much of it is uploaded, from 0 to 1; null when it is done.
  final double? progress;

  /// The error message.
  final Widget? error;

  /// Its size as text: 820 KB or 2.4 MB.
  String? get size {
    final b = bytes;
    if (b == null) return null;
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) return '${(b / 1024).round()} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedUploadFile &&
      other.name == name &&
      other.bytes == bytes &&
      other.progress == progress &&
      other.error == error;

  @override
  int get hashCode => Object.hash(name, bytes, progress, error);
}

/// A field for files: a button to choose one, a place to drop one, and the
/// [files] below it with their progress and a remove button.
///
/// It doesn't choose files itself: open your file picker in [onPressed]. When
/// your app takes dropped files, set [dragging] while one is over the field;
/// when it doesn't, set [acceptsDrops] to false.
///
/// A screen reader reads it as [labelText].
///
/// ```dart
/// FrostedFileUpload(labelText: 'Attachments', hintText: 'PDF or images, up to 10 MB', onPressed: pick, files: files, onRemoved: (f) => setState(() => files.remove(f)))
/// ```
class FrostedFileUpload extends StatelessWidget {
  /// A field for files.
  const FrostedFileUpload({
    this.labelText,
    this.label,
    this.onPressed,
    this.files = const [],
    this.onRemoved,
    this.hintText,
    this.hint,
    this.dragging = false,
    this.acceptsDrops = true,
    this.errorText,
    this.error,
    this.style,
    super.key,
  }) : assert(
         labelText != null || label != null,
         'A field is named by labelText, label or both.',
       );

  /// The label above the field.
  final String? labelText;

  /// The label as a widget, instead of [labelText]. A screen reader reads
  /// [labelText], or the text of a [Text].
  final Widget? label;

  /// Called by the button to choose a file; null disables it.
  final VoidCallback? onPressed;

  /// The files so far.
  final List<FrostedUploadFile> files;

  /// Called with a file to remove; null leaves the remove buttons out.
  final ValueChanged<FrostedUploadFile>? onRemoved;

  /// What it takes, as "PDF or images, up to 10 MB".
  final String? hintText;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// Whether a file is being dragged over it.
  final bool dragging;

  /// Whether files can be dropped on it. Without it the field shows only the
  /// button.
  final bool acceptsDrops;

  /// The error message below it; null for none.
  final String? errorText;

  /// The error message as a widget, instead of [errorText]. A screen reader
  /// reads [errorText], or the text of a [Text].
  final Widget? error;

  /// Its style, over [FrostedComponentThemes.fileUpload], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.fileUpload],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    // Its own error, or that of a field round it.
    final wrong =
        error != null ||
        errorText != null ||
        RawInputDecorator.isErrorOf(context);
    final well = FrostedWell(
      radius: t.corner(RawCorner.large, FrostedCorners.r18),
      focused: dragging,
      error: wrong,
      child: Padding(
        padding: const EdgeInsets.all(FrostedSpacing.s20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: FrostedSpacing.s10,
            children: [
              FrostedGlyph(
                RawGlyph.upload,
                size: 24,
                color: t.colorScheme.textSecondary,
              ),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: FrostedSpacing.s8,
                runSpacing: FrostedSpacing.s6,
                children: [
                  // The button the keyboard reaches says the file is wrong.
                  MergeSemantics(
                    child: Semantics(
                      validationResult: wrong
                          ? SemanticsValidationResult.invalid
                          : SemanticsValidationResult.none,
                      child: FrostedButton.glass(
                        size: FrostedButtonSize.small,
                        onPressed: onPressed,
                        child: Text(words.chooseFile),
                      ),
                    ),
                  ),
                  if (acceptsDrops)
                    Text(words.dropFile, style: t.textTheme.bodySmall),
                ],
              ),
              if (hint case final shown?)
                DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodySmall,
                  child: shown,
                )
              else if (hintText case final words?)
                Text(
                  words,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
    return RawErrorAnnouncer(
      errorText: errorText ?? frostedPlainText(error),
      child: Semantics(
        container: true,
        label: labelText ?? frostedPlainText(label),
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            ExcludeSemantics(
              child: label != null
                  ? DefaultTextStyle.merge(
                      style: FrostedTheme.pageOf(context).textTheme.labelMedium
                          .c(
                            FrostedTheme.pageOf(context)
                                .colorScheme
                                .textSecondary,
                          ),
                      child: label!,
                    )
                  : Text(
                      labelText!,
                      style: FrostedTheme.pageOf(context).textTheme.labelMedium
                          .c(
                            FrostedTheme.pageOf(context)
                                .colorScheme
                                .textSecondary,
                          ),
                    ),
            ),
            well,
            for (final file in files)
              _FileRow(
                file: file,
                onRemoved: onRemoved == null ? null : () => onRemoved!(file),
              ),
            if (error ?? (errorText == null ? null : Text(errorText!))
                case final wrong?)
              FrostedErrorText(child: wrong),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        IterableProperty<FrostedUploadFile>(
          'files',
          files,
          defaultValue: const [],
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<FrostedUploadFile>>.has(
          'onRemoved',
          onRemoved,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'))
      ..add(
        FlagProperty(
          'acceptsDrops',
          value: acceptsDrops,
          ifFalse: 'takes no drops',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.onRemoved});

  final FrostedUploadFile file;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final words = FrostedLocalizations.of(context);
    final progress = file.progress;
    return FrostedGlass(
      material: FrostedMaterial.pane,
      radius: BorderRadius.circular(
        t.corner(RawCorner.medium, FrostedCorners.r12),
      ),
      ring: frostedLitEdge(t, t.colorScheme.border),
      padding: const EdgeInsetsDirectional.fromSTEB(
        14,
        10,
        6,
        10,
      ).resolve(Directionality.of(context)),
      child: Row(
        spacing: FrostedSpacing.s10,
        children: [
          Icon(FrostedGlyphs.file, size: 18, color: t.colorScheme.textTertiary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: FrostedSpacing.s4,
              children: [
                frostedText(
                  context,
                  file.name,
                  t.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (file.error case final error?)
                  FrostedErrorText(
                    child: frostedText(context, error, const TextStyle()),
                  )
                else if (progress != null)
                  FrostedLinearProgressIndicator(
                    value: progress,
                    label: frostedPlainText(file.name) ?? '',
                    minHeight: 4,
                  )
                else if (file.size case final size?)
                  Text(
                    FrostedSharedLocalizations.of(context)
                        .fileSize(file.bytes!, size),
                    style: t.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (onRemoved case final remove?)
            FrostedPressable(
              onPressed: remove,
              semanticLabel: words.removeFile(
                frostedPlainText(file.name) ?? '',
              ),
              radius: 14,
              child: SizedBox.square(
                dimension: 28,
                child: FrostedGlyph(
                  RawGlyph.close,
                  size: 16,
                  color: t.colorScheme.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Check row and choices
// ---------------------------------------------------------------------------

/// A row with a [label], perhaps a [note], and a checkbox at the end. A press
/// anywhere on the row changes it. A screen reader reads one checkbox.
///
/// With [tristate] the value can also be null, for partly checked. With null as
/// [onChanged] it is disabled.
///
/// ```dart
/// FrostedCheckRow(label: Text('Email me a receipt'), note: Text('Sent to the address on file'), value: receipt, onChanged: (v) => setState(() => receipt = v ?? false))
/// ```
class FrostedCheckRow extends StatelessWidget {
  /// A row with a [label] and a checkbox.
  const FrostedCheckRow({
    required this.label,
    required this.value,
    this.note,
    this.onChanged,
    this.enabled = true,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(tristate || value != null, 'Only a tristate check is mixed.');

  /// The label.
  final Widget label;

  /// The text below the label.
  final Widget? note;

  /// Whether it is checked; null for partly.
  final bool? value;

  /// Called with the next value; null disables the row.
  final ValueChanged<bool?>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a press also goes to partly checked.
  final bool tristate;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => tristate ? false : true,
  };

  /// Its style, over [FrostedComponentThemes.row], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.row],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final change = enabled ? onChanged : null;
    final words = note;
    Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: FrostedSpacing.s6),
        child: Row(
          spacing: FrostedSpacing.s12,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: FrostedSpacing.s2,
                children: [
                  frostedText(context, label, t.textTheme.titleMedium),
                  if (words != null)
                    frostedText(context, words, t.textTheme.bodyMedium),
                ],
              ),
            ),
            // The check is the row's picture: the row is the control.
            ExcludeFocus(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: FrostedCheckbox(
                    value: value,
                    semanticLabel: frostedPlainText(label) ?? '',
                    tristate: tristate,
                    onChanged: change == null ? null : (_) {},
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    row = FrostedDim(off: !enabled, child: row);
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: change == null ? null : () => change(_next),
      semanticLabel: words == null
          ? frostedPlainText(label)
          : '${frostedPlainText(label) ?? ''}, $words',
      role: FrostedPressRole.control,
      checked: value ?? false,
      excludeChild: true,
      radius: t.corner(RawCorner.small, FrostedCorners.r10),
      child: row,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'));
  }
}

/// A group of checkboxes for one question, with a label, a help text and an
/// error message like a [FrostedFormField]. The value is a [Set].
///
/// [selectAllLabel] adds a checkbox above them that selects all, and
/// [direction] puts them side by side.
///
/// Each row is a Tab stop, and Space checks it. A screen reader reads the label
/// with the group. With null as [onChanged] all are disabled.
///
/// ```dart
/// FrostedCheckboxGroup<String>(labelText: 'Notify me about', options: const ['Bills', 'Budgets'], labelOf: (v) => v, value: topics, onChanged: (next) => setState(() => topics = next))
/// ```
class FrostedCheckboxGroup<T> extends StatelessWidget {
  /// A checkbox for each of [options].
  const FrostedCheckboxGroup({
    required this.options,
    required this.labelOf,
    this.value,
    this.initialValue = const {},
    this.onChanged,
    this.isEnabled,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.selectAllLabel,
    this.direction = Axis.vertical,
    this.style,
    super.key,
  });

  /// The options.
  final List<T> options;

  /// The label of an option.
  final String Function(T value) labelOf;

  /// The selected options; null leaves them to the widget, which starts with
  /// [initialValue].
  final Set<T>? value;

  /// The options selected at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the selected options; null disables the group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether an option can be changed; null for all. The others keep their
  /// value, also when all are selected at once.
  final bool Function(T value)? isEnabled;

  /// The label above the checkboxes.
  final String? labelText;

  /// The help text below them.
  final String? helperText;

  /// The error message below them; null for none.
  final String? errorText;

  /// Whether an answer is needed.
  final bool required;

  /// The label of a checkbox that selects all or none; null for none.
  final String? selectAllLabel;

  /// Whether they are below each other or side by side.
  final Axis direction;

  /// The style of the checkboxes, over [FrostedComponentThemes.checkbox].
  ///
  /// Doesn't use `iconColor` and `padding`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedFormField(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: onChanged != null,
    // Each check keeps its own node under the field's name and hint, so a
    // tap through semantics reaches the check it lands on.
    mergeSemantics: false,
    child: RawCheckboxGroup<T>(
      options: options,
      value: value,
      initialValue: initialValue,
      onChanged: onChanged,
      isEnabled: isEnabled,
      builder: (context, group) {
        final rows = [
          for (final item in group.items)
            _GroupCheckRow(
              key: ObjectKey(item.value),
              label: labelOf(item.value),
              value: item.checked,
              onChanged: item.onChanged,
              style: style,
            ),
        ];
        final list = direction == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rows,
              )
            : Wrap(spacing: FrostedSpacing.s16, children: rows);
        final all = selectAllLabel;
        if (all == null) return list;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GroupCheckRow(
              label: all,
              value: group.allChecked,
              onChanged: group.onAllChanged,
              style: style,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: FrostedSpacing.s24,
              ),
              child: list,
            ),
          ],
        );
      },
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(IterableProperty<T>('value', value, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initialValue',
          initialValue,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)?>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(
        StringProperty('selectAllLabel', selectAllLabel, defaultValue: null),
      )
      ..add(
        EnumProperty<Axis>('direction', direction, defaultValue: Axis.vertical),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// One row of a FrostedCheckboxGroup: the check before its words, the whole
// row one checkbox that takes the tap, the focus and Space, ringed as a
// pressable is.
class _GroupCheckRow extends StatelessWidget {
  const _GroupCheckRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
  });

  final String label;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wrong = RawInputDecorator.isErrorOf(context);
    final change = onChanged;
    final h = t.controlHeights.atDensity(t.density).medium;
    return RawButton(
      // Mixed goes to checked.
      onPressed: change == null ? null : () => change(value != true),
      role: RawButtonRole.checkbox,
      checked: value ?? false,
      mixed: value == null,
      isError: wrong,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => frostedPressableSurface(
        context,
        states,
        FrostedDim(
          off: change == null,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s8,
              children: [
                // The check is the row's picture: the row is the control.
                ExcludeFocus(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: FrostedCheckbox(
                        value: value,
                        semanticLabel: label,
                        tristate: true,
                        error: wrong,
                        style: style,
                        onChanged: change == null ? null : (_) {},
                      ),
                    ),
                  ),
                ),
                Flexible(child: Text(label, style: t.textTheme.titleMedium)),
              ],
            ),
          ),
        ),
        radius: t.corner(RawCorner.medium, FrostedChromeMetrics.rowMarkRadius),
        // Lit as a list row is: the plate bleeds past the check and the
        // words by the same step on both sides, the words on the group's
        // keyline.
        ringInsets: const EdgeInsets.symmetric(
          horizontal: -FrostedChromeMetrics.rowMarkBleed,
        ),
        ringInside: true,
      ),
    );
  }
}

/// Chips to select one of several values. They wrap when the line is full. A
/// screen reader reads a group of radio buttons.
///
/// With null as [onChanged] they are disabled.
///
/// ```dart
/// FrostedChoices<String>(semanticLabel: 'Size', options: const [FrostedSelectOption('s', Text('Small')), FrostedSelectOption('m', Text('Medium')), FrostedSelectOption('l', Text('Large'))], value: size, onChanged: (v) => setState(() => size = v))
/// ```
class FrostedChoices<T> extends StatelessWidget {
  /// Chips for [options], of which [value] is selected.
  const FrostedChoices({
    required this.options,
    this.value,
    this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The options.
  final List<FrostedSelectOption<T>> options;

  /// The selected value; null for none.
  final T? value;

  /// Called with the value of the pressed chip; null disables them.
  final ValueChanged<T>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.choiceGroup], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.choiceGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final change = onChanged;
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      // The chips stand 8 apart, their targets taking the room between
      // them (ui_core's chip group), so a run reads as one group.
      child: FrostedOneChoice(
        child: RawChipGroup(
          spacing: FrostedSpacing.s8,
          runSpacing: FrostedSpacing.s8,
          children: [
            for (final o in options)
              FrostedChip(
                o.label,
                selected: o.value == value,
                isEnabled: o.enabled && change != null,
                onPressed: change == null ? null : () => change(o.value),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedSelectOption<T>>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
