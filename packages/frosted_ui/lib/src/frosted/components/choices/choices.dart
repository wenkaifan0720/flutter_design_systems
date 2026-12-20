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

/// One choice of a [FrostedRadioGroup]: its [value], its [label], a quiet
/// [note] under it, what follows its text ([suffix]: a palette's
/// swatches), and whether it can be chosen ([enabled]). Built by the group
/// it stands in.
///
/// ```dart
/// FrostedRadioGroup<String>(labelText: 'Plan', value: plan, onChanged: setPlan, options: const [FrostedRadio('free', Text('Free')), FrostedRadio('pro', Text('Pro'), note: Text('Billed yearly'))])
/// ```
class FrostedRadio<T> extends StatelessWidget {
  /// A choice of [value], named [label].
  const FrostedRadio(
    this.value,
    this.label, {
    this.note,
    this.suffix,
    this.enabled = true,
    this.style,
    super.key,
  });

  /// What choosing it sets.
  final T value;

  /// Its text.
  final Widget label;

  /// A line under the text.
  final Widget? note;

  /// What follows the text, right beside them at any width, as an input's
  /// suffix follows its text: a palette's swatches, so they read as that
  /// palette's colours. It is drawn, not read: the [label] names the choice.
  final Widget? suffix;

  /// Whether it can be chosen.
  final bool enabled;

  /// This choice's own style, over `FrostedThemeData.components.radio`:
  /// the mark's fill (selected when chosen), the dot's colour
  /// (foreground), the ring's colour or whole side, the mark's shape and
  /// the text's style and the space round the text (padding; 8 above and
  /// below by default), each per state, and the mark's size (fixedSize; 22
  /// square by default, the dot growing with it). The row stays at least
  /// 40 tall however small the mark.
  ///
  /// ```dart
  /// FrostedRadio(
  ///   'card',
  ///   Text('Card'),
  ///   style: const FrostedStyle(
  ///     edge: WidgetStatePropertyAll(Color(0xFF5B5BD6)),
  ///   ),
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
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
      final shape = s.cut(FrostedCorners.full);
      final fill = s.fill;
      final side = s.side;
      // The opening is a small bead of glass in a field's language: a well a
      // step deeper than the glass it stands on, shaded along its top inside
      // edge, its rim the lit hairline by day and the night glass's rim by
      // night, never a dark line. Chosen, the bead takes a little more frost
      // and a dot is printed at its centre in the words' ink. The keyboard's
      // focus lights its rim, and by day it rises.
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
                            : t.colorScheme.textPrimary),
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
      child: RawRadio<T>(
        value: value,
        mouseCursor: _radioCursor,
        toggleable: false,
        focusNode: slot.node,
        autofocus: false,
        groupRegistry: RadioGroup.maybeOf<T>(context),
        enabled: enabled && slot.takesChoice,
        // RawRadio shows a hover only while Flutter's highlight mode is
        // traditional; the row shows one wherever a pointer rests on it, as
        // before.
        builder: (context, radio) => FrostedPointerHover(
          builder: (context, hovered) {
            final states = <WidgetState>{
              ...radio.states,
              if (hovered && radio.isInteractive) WidgetState.hovered,
              if (radio.downPosition != null) WidgetState.pressed,
            };
            return Semantics(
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

  /// Whether the group is wrong.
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

/// One choice of several, all in view: [options] down the column, each a
/// round bead of glass before its text (the chosen one's a little clearer,
/// a dot printed at its centre), the whole row its target. The page owns
/// [value]; a null [onChanged] leaves them inert. A screen reader hears
/// [labelText] over a group of radio buttons, each checked or not. Flutter's
/// [RadioGroup] is the behaviour, each option a [RawRadio], with ui_core's
/// [RawRadioGroupTraversal] inside: one Tab stop, on the chosen option (else
/// the first that can be chosen), and the four arrows choose as they move,
/// in reading order, wrapping and passing over a disabled option.
///
/// ```dart
/// FrostedRadioGroup<String>(labelText: 'Delivery', value: speed, onChanged: (v) => setState(() => speed = v), options: const [FrostedRadio('standard', Text('Standard'), note: Text('3 to 5 days')), FrostedRadio('express', Text('Express'), note: Text('Tomorrow'))])
/// ```
class FrostedRadioGroup<T> extends StatelessWidget {
  /// The [options], [value] chosen.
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

  /// The choices, in order.
  final List<FrostedRadio<T>> options;

  /// The chosen value; null when none is.
  final T? value;

  /// Called with the value chosen.
  final ValueChanged<T>? onChanged;

  /// The group's name, printed over it and spoken.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// What is wrong with the choice, under it in the over text colour.
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// This part's style, over the theme's `components.choiceGroup`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
    return Semantics(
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
                    final wrong? => Semantics(
                      liveRegion: true,
                      child: FrostedErrorText(child: wrong),
                    ),
                    null => null,
                  },
                ),
              ],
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

/// A chip: a short choice, filter, act or entry on the 32 glass capsule in
/// its hairline (the filter chips'), its [icon] before its [label]; while
/// [selected], the ink act with its word in white. With [onDeleted] it
/// carries a close at its end, its own target, read as [deleteLabel] (the
/// localized "Remove" and the label by default). Without [onPressed] it
/// states; with it, it acts (and with [selected], toggles). Its target is
/// the base, 40.
///
/// ```dart
/// FrostedChip(Text('Vegetarian'), selected: veg, onPressed: () => setState(() => veg = !veg))
/// ```
///
/// ```dart
/// FrostedChip(Text('ines@park.studio'), icon: Icon(FrostedGlyphs.email), onDeleted: () => remove(email))
/// ```
class FrostedChip extends StatelessWidget {
  /// A chip saying [label].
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

  /// Its text.
  final Widget label;

  /// What a press does; null for a chip that only states.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether it stands chosen; null for a chip that is not a choice.
  final bool? selected;

  /// Removes it; null draws no close.
  final VoidCallback? onDeleted;

  /// The close's spoken name.
  final String? deleteLabel;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it takes presses.
  final bool isEnabled;

  /// This chip's own style, over `FrostedThemeData.components.chip`: its
  /// fill, foreground, edge or side (drawn in place of the hairline ring),
  /// overlay, shape, padding, minimum size, text style and icon size, each
  /// per state (selected while [selected] is true).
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
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
      // Chosen, the chip, a part of its own, turns to thicker, brighter
      // glass raised a little off the row, with a check printed where its
      // glyph stands: never a fill of ink. Unchosen, a choice is an empty
      // opening, its glass a step deeper by day, as a segmented track's: the
      // white plate would stand on white glass by its check alone. A tag
      // that is no choice keeps the plain glass.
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

/// A score out of [max] stars: each star drawn in the signature band when
/// it is reached (half a star with [allowHalf]), a ring of the strong
/// hairline when it is not. With [onChanged] a press or a drag along the
/// row sets it (a pointer resting over it shows what a press would set),
/// the arrow keys step it, Home or 0 clears it, End fills it and a digit
/// sets that many; without, it only states. Read aloud as [semanticLabel] and
/// "3 of 5". ui_core's [RawRating] is the behaviour.
///
/// ```dart
/// FrostedRating(value: stars, semanticLabel: 'Your rating', onChanged: (v) => setState(() => stars = v))
/// ```
///
/// ```dart
/// FrostedRating(value: 4.5, semanticLabel: 'Average', allowHalf: true, size: 16)
/// ```
class FrostedRating extends StatelessWidget {
  /// [value] stars of [max].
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

  /// The score.
  final double value;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// Called with the score set; null leaves it stating.
  final ValueChanged<double>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// How many stars.
  final int max;

  /// Whether a score may end in half a star.
  final bool allowHalf;

  /// A star's size.
  final double size;

  /// This part's style, over the theme's `components.rating`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
          // lit hairline by day and the night glass's rim by night.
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

/// The focus ring round [builder]'s control while the keyboard, not a
/// pointer, holds [focusNode] (its own when null).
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

  /// How much of the star is reached, 0 to 1.
  final double fill;
  final Gradient band;

  /// The empty star's body and its rim.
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

/// A file of a [FrostedFileUpload]: its [name], its size in [bytes], how
/// far its upload has gone ([progress], null once done), and what went
/// wrong ([error]).
@immutable
class FrostedUploadFile {
  /// A file named [name].
  const FrostedUploadFile(this.name, {this.bytes, this.progress, this.error});

  /// Its name.
  final Widget name;

  /// Its size.
  final int? bytes;

  /// How far it has gone up, 0 to 1; null when it is up.
  final double? progress;

  /// What went wrong with it.
  final Widget? error;

  /// Its size as a person reads it: 820 KB, 2.4 MB.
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

/// Where files are given: a glass well with the upload glyph, the glass
/// Choose a file and the invitation to drop one, then the [files] given so
/// far, each its name and size with its upload's progress and a remove. The
/// package picks no files itself: [onPressed] opens the app's picker, and an
/// app that takes drops sets [dragging] while one is over it (the well's
/// rim brightens and glows in light mode, takes the accent in dark mode, as a field
/// holding focus does; with an [errorText] it warms to the over hue). An
/// app that takes no drops there (on a phone, say) sets [acceptsDrops]
/// false, and the well offers Choose a file alone. Read aloud as
/// [labelText].
///
/// ```dart
/// FrostedFileUpload(labelText: 'Attachments', hintText: 'PDF or images, up to 10 MB', onPressed: pick, files: files, onRemoved: (f) => setState(() => files.remove(f)))
/// ```
class FrostedFileUpload extends StatelessWidget {
  /// A place for files, called [labelText].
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

  /// What the files are for, printed over the well and spoken.
  final String? labelText;

  /// [labelText] as a widget of the app's own, drawn in its place in the
  /// label's type and text colour; [labelText] (or a [Text]'s words) is the name a
  /// screen reader hears.
  final Widget? label;

  /// Opens the app's file picker; null makes it inert.
  final VoidCallback? onPressed;

  /// The files given so far.
  final List<FrostedUploadFile> files;

  /// Removes a file; null draws no remove.
  final ValueChanged<FrostedUploadFile>? onRemoved;

  /// What it takes ("PDF or images, up to 10 MB").
  final String? hintText;

  /// [hintText] as a widget of the app's own, drawn in the empty field in
  /// its place.
  final Widget? hint;

  /// Whether a dragged file is over it.
  final bool dragging;

  /// Whether the app takes files dropped on it: the well then invites a drop
  /// beside Choose a file ("or drop it here"). False, where none is taken (a
  /// phone, a platform with no drops), leaves the invitation out, and
  /// [hintText] says what the files are for.
  final bool acceptsDrops;

  /// What is wrong, under it in the over text colour.
  final String? errorText;

  /// [errorText] as a widget of the app's own, drawn in its place in the
  /// over text colour; the field is wrong while either is given, and [errorText] (or
  /// a [Text]'s words) is what a screen reader hears.
  final Widget? error;

  /// This part's style, over the theme's `components.fileUpload`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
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
    return Semantics(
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
                    style: FrostedTheme.pageOf(context).textTheme.labelMedium.c(
                      FrostedTheme.pageOf(context).colorScheme.textSecondary,
                    ),
                    child: label!,
                  )
                : Text(
                    labelText!,
                    style: FrostedTheme.pageOf(context).textTheme.labelMedium.c(
                      FrostedTheme.pageOf(context).colorScheme.textSecondary,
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
            Semantics(liveRegion: true, child: FrostedErrorText(child: wrong)),
        ],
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
              semanticLabel:
                  '${words.remove} ${frostedPlainText(file.name) ?? ''}',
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

/// A checkbox with its text as one row (Material's `CheckboxListTile`):
/// the [label] in the body over a quiet [note], the check at the row's end,
/// at least 52 tall; a press anywhere on the row turns it. Read aloud as
/// one checkbox named [label]. [tristate] lets it go round through mixed
/// (a null [value]); a null [onChanged] leaves it faded and inert.
///
/// ```dart
/// FrostedCheckRow(label: Text('Email me a receipt'), note: Text('Sent to the address on file'), value: receipt, onChanged: (v) => setState(() => receipt = v ?? false))
/// ```
class FrostedCheckRow extends StatelessWidget {
  /// A row named [label], checked by [value].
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

  /// The row's words.
  final Widget label;

  /// A quiet line under them.
  final Widget? note;

  /// Whether it is checked; null is mixed.
  final bool? value;

  /// Hands over the next state; null leaves the row inert.
  final ValueChanged<bool?>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Whether a row that can change may change now: false paints it disabled.
  final bool enabled;

  /// Whether a press goes round through mixed.
  final bool tristate;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => tristate ? false : true,
  };

  /// This part's style, over the theme's `components.row`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// Checkboxes for one question, under one label: a [FrostedFormField]'s
/// [labelText] over a check per one of [options], each before its words
/// with the whole row one target, and the help or the error under them. The
/// set's value is one [Set]. [selectAllLabel] adds a check over the
/// options, mixed (a bar) while only some are checked, the options set in
/// under it. [direction] [Axis.horizontal] lays them along a row, wrapping.
///
/// Each row is its own Tab stop and Space checks it. The label names the
/// group to a screen reader and the error (else the help) is its hint; in
/// error each check prints its mark in the over ink and says it is invalid.
/// A null [onChanged] disables them.
///
/// Reads [style] as [FrostedCheckbox] does, over the theme's
/// `components.checkbox`.
///
/// ```dart
/// FrostedCheckboxGroup<String>(labelText: 'Notify me about', options: const ['Bills', 'Budgets'], labelOf: (v) => v, value: topics, onChanged: (next) => setState(() => topics = next))
/// ```
class FrostedCheckboxGroup<T> extends StatelessWidget {
  /// A check per one of [options], under one label.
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

  /// The options, in order.
  final List<T> options;

  /// Each option's words, beside its check, which a screen reader says too.
  final String Function(T value) labelOf;

  /// The checked options, the caller's; null: its own, from [initialValue].
  final Set<T>? value;

  /// The options checked at first while [value] is null.
  final Set<T> initialValue;

  /// Called with the checked options after a press; null disables the
  /// group.
  final ValueChanged<Set<T>>? onChanged;

  /// Whether one option can be changed; all can when null. One that can't
  /// keeps its state, also under the select-all check's press.
  final bool Function(T value)? isEnabled;

  /// The question the checks answer, over them.
  final String? labelText;

  /// Help under the checks.
  final String? helperText;

  /// What is wrong, under the checks; null while the answer is fine.
  final String? errorText;

  /// Whether it must be answered.
  final bool required;

  /// The words of a check over the options that checks or clears them all;
  /// null: none.
  final String? selectAllLabel;

  /// Down the page (the default) or along a row.
  final Axis direction;

  /// The checks' style, over the theme's `components.checkbox`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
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

/// One value of a few, as a run of chips (tiles of Material's
/// `ChoiceChip`): each option a [FrostedChip], the chosen one lit, wrapping
/// onto a new line when the row runs out, 8 apart. A screen reader hears a
/// group named [semanticLabel] of radios, the chosen one checked. A null
/// [onChanged] leaves them inert; a disabled option stands faded.
///
/// ```dart
/// FrostedChoices<String>(semanticLabel: 'Size', options: const [FrostedSelectOption('s', Text('Small')), FrostedSelectOption('m', Text('Medium')), FrostedSelectOption('l', Text('Large'))], value: size, onChanged: (v) => setState(() => size = v))
/// ```
class FrostedChoices<T> extends StatelessWidget {
  /// Chips over [options], [value] lit.
  const FrostedChoices({
    required this.options,
    this.value,
    this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The choices, in reading order.
  final List<FrostedSelectOption<T>> options;

  /// The chosen value; null lights none.
  final T? value;

  /// Hands over the value pressed.
  final ValueChanged<T>? onChanged;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.choiceGroup`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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
      child: FocusTraversalGroup(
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
