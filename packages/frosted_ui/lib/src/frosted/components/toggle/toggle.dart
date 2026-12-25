import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/cap.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/menu_wake.dart';
import '../../parts/panel.dart';
import '../../parts/solid.dart';
import '../../theme.dart';
import '../controls/controls.dart';
import '../pressable/pressable.dart' show FrostedPointerHover;
import '../../parts/styled.dart';
import '../../parts/words.dart';

// ---------------------------------------------------------------------------
// Toggle group
// ---------------------------------------------------------------------------

/// A strip of toggles (shadcn's ToggleGroup, a toolbar's Bold, Italic,
/// Underline): [segments] on the tint, the ones that are on standing on the
/// chosen plate (the brightest glass on the strip) with the text colour and semibold,
/// as [FrostedSegmentedButton] draws its choice. With [multiSelectionEnabled] each toggles on its own; without, it is one
/// choice and a press on the chosen one keeps it unless [emptySelectionAllowed]. One
/// Tab stop for the strip, Space or Return to press. Several at once,
/// ui_core's [RawSegmentedButton] is the behaviour: the arrows move between
/// the toggles. One at a time it is a group of radio buttons, Flutter's
/// [RadioGroup] with ui_core's [RawRadioGroupTraversal] inside: Tab lands on
/// the chosen toggle and the four arrows choose as they move, wrapping.
///
/// ```dart
/// FrostedToggleGroup<String>(semanticLabel: 'Text style', multiSelectionEnabled: true, segments: const [FrostedButtonSegment('b', Text('Bold')), FrostedButtonSegment('i', Text('Italic'))], selected: styles, onSelectionChanged: (v) => setState(() => styles = v))
/// ```
class FrostedToggleGroup<T> extends StatelessWidget {
  /// A strip of [segments], [selected] on.
  const FrostedToggleGroup({
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The toggles, in order.
  final List<FrostedButtonSegment<T>> segments;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the values on after a press; null leaves the strip inert.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether any number may be on (else one).
  final bool multiSelectionEnabled;

  /// Whether none may be on.
  final bool emptySelectionAllowed;

  /// What a screen reader calls the strip.
  final String? semanticLabel;

  /// This part's style, over the theme's `components.toggleGroup`: the strip's
  /// own surface's fill, edge or side, outline, shadows and depth
  /// ([FrostedStyled.isSurface]), the space round its toggles, its size, and its
  /// words and glyphs; each toggle keeps its own typeface.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.toggleGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    // Large text grows the plates by its extra line (200% cut the words).
    final height = frostedGrownHeight(
      context,
      t.controlHeights.atDensity(t.density).medium -
          2 * FrostedChromeMetrics.segmentsInset,
      t.textTheme.labelSmall,
    );
    const inset = FrostedChromeMetrics.segmentsInset;
    final labels = {for (final s in segments) s.value: s.label};
    // The strip is drawn at the plates' height and the inset round them;
    // each toggle's target (the floor, 40) overhangs it, centred.
    final target = FrostedBreakpoints.hitTargetOf(context);
    final strip = height + 2 * inset;
    final reach = math.max(strip, target);
    // An app's outline for the strip: each toggle's plate runs concentric
    // inside it, the strip's inset less; nothing given, the look's pills.
    final plateCut = FrostedStyleLayers(
      style,
      t.components.toggleGroup,
      const <WidgetState>{},
      t,
    ).within(FrostedCorners.full, own: height / 2, by: inset, height: height);
    final plate = (
      FrostedStyleLayers.radiusOf(plateCut, height, height / 2),
      plateCut,
    );
    // The strip stands at its toggles' width at the start of a wider field,
    // as the segmented strip does, its wash no wider than they are.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        height: reach,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              top: (reach - strip) / 2,
              bottom: (reach - strip) / 2,
              child: FrostedGlass(
                material: FrostedMaterial.paint,
                radius: BorderRadius.circular(height / 2 + inset),
                color: frostedWash(context, t.glass.tint),
              ),
            ),
            // The strip's style is its face's: each toggle keeps its own.
            Padding(
              padding:
                  FrostedStyleLayers(
                    style,
                    t.components.toggleGroup,
                  ).paddingIn(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(horizontal: inset),
              // Toggles too wide for their row (long words, large text)
              // scroll along the strip rather than spill out of it.
              child: FrostedPartSurface.taken(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _group(
                    context,
                    t,
                    height,
                    reach,
                    target,
                    labels,
                    plate,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(
    BuildContext context,
    FrostedThemeData t,
    double height,
    double reach,
    double target,
    Map<T, Widget> labels,
    (double, OutlinedBorder?) plateShape,
  ) {
    final (round, cut) = plateShape;
    Widget row(BuildContext context, List<Widget> items) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedChromeMetrics.segmentsGap,
      children: items,
    );
    Widget toggle(T value, Set<WidgetState> states) {
      final on = states.contains(WidgetState.selected);
      final lit = states.contains(WidgetState.pressed);
      var words = t.textTheme.labelSmall;
      if (on) words = words.semibold.c(t.colorScheme.textPrimary);
      final motion = FrostedMotion.of(context);
      // An on toggle stands on the chosen plate, the brightest glass on the
      // strip, as a segmented button's choice does; it fades in and out.
      final plate = SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: motion.fast,
                curve: motion.curve,
                child: FrostedChosenPlate(
                  radius: BorderRadius.circular(round),
                  shape: cut,
                ),
              ),
            ),
            FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(round),
              shape: cut,
              color: !on && lit ? t.glass.fill : null,
              padding: t.density.padding(
                const EdgeInsets.symmetric(
                  horizontal: FrostedChromeMetrics.segmentInset,
                ),
              ),
              child: Center(
                widthFactor: 1,
                child: frostedText(
                  context,
                  labels[value] ?? Text('$value'),
                  words,
                  maxLines: 1,
                  softWrap: false,
                  cap: true,
                ),
              ),
            ),
          ],
        ),
      );
      // An on toggle's words stand on the plate: its ink where the page's
      // takes the backdrop's (FrostedPageForeground).
      final face = FrostedDim(
        off: states.contains(WidgetState.disabled),
        child: on ? FrostedPageForegroundScope.onFill(context, plate) : plate,
      );
      // The toggle answers the whole target round its plate: at least
      // as wide, as tall as the reach.
      return SizedBox(
        height: reach,
        child: Center(
          widthFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: target),
            child: frostedRingFor(states, face, radius: round, shape: cut),
          ),
        ),
      );
    }

    final values = [for (final s in segments) s.value];
    final minimum = Size(FrostedChromeMetrics.segmentMinWidth, height);
    if (multiSelectionEnabled) {
      return RawSegmentedButton<T>(
        options: values,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: true,
        emptySelectionAllowed: emptySelectionAllowed,
        labelOf: (value) => frostedPlainText(labels[value]) ?? '$value',
        semanticLabel: semanticLabel,
        minimumSize: minimum,
        layoutBuilder: row,
        itemBuilder: (context, value, states) => toggle(value, states),
      );
    }
    // One at a time: a group of radio buttons, each toggle one of Flutter's
    // radios drawing the same plate as before.
    final change = onSelectionChanged;
    final chosen = selected.isEmpty ? null : selected.first;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: RadioGroup<T>(
        groupValue: chosen,
        onChanged: (value) {
          if (change == null) return;
          // A press on the chosen toggle keeps it, or with [allowEmpty]
          // clears it.
          if (value != null) {
            change({value});
          } else if (emptySelectionAllowed) {
            change(<T>{});
          }
        },
        child: RawRadioGroupTraversal<T>(
          child: row(context, [
            for (final value in values)
              _ToggleRadio<T>(
                key: ObjectKey(value),
                value: value,
                enabled: change != null,
                toggleable: emptySelectionAllowed,
                label: frostedPlainText(labels[value]) ?? '$value',
                minimumSize: minimum,
                face: (states) => toggle(value, states),
              ),
          ]),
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
      ..add(IterableProperty<FrostedButtonSegment<T>>('segments', segments))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'allowEmpty',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// One toggle of a one-at-a-time [FrostedToggleGroup]: a RawRadio of the
// group's RadioGroup, at least [minimumSize] (its plate centred in it), the
// whole of it its target, named [label] and drawn by [face] from the radio's
// states.
class _ToggleRadio<T> extends StatefulWidget {
  const _ToggleRadio({
    required this.value,
    required this.enabled,
    required this.toggleable,
    required this.label,
    required this.minimumSize,
    required this.face,
    super.key,
  });

  final T value;
  final bool enabled;
  final bool toggleable;
  final String label;
  final Size minimumSize;
  final Widget Function(Set<WidgetState> states) face;

  @override
  State<_ToggleRadio<T>> createState() => _ToggleRadioState<T>();
}

class _ToggleRadioState<T> extends State<_ToggleRadio<T>> {
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RawRadio<T>(
      value: widget.value,
      mouseCursor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? MouseCursor.defer
            : SystemMouseCursors.click,
      ),
      toggleable: widget.toggleable,
      focusNode: _node,
      autofocus: false,
      groupRegistry: RadioGroup.maybeOf<T>(context),
      enabled: widget.enabled,
      // RawRadio shows a hover only while Flutter's highlight mode is
      // traditional; the face shows one wherever a pointer rests on it, as
      // before.
      builder: (context, radio) => FrostedPointerHover(
        builder: (context, hovered) => Semantics(
          label: widget.label,
          child: ExcludeSemantics(
            child: MetaData(
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: widget.minimumSize.width,
                  minHeight: widget.minimumSize.height,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: widget.face({
                    ...radio.states,
                    if (hovered && radio.isInteractive) WidgetState.hovered,
                    if (radio.downPosition != null) WidgetState.pressed,
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Split button
// ---------------------------------------------------------------------------

/// A button with a second half that opens more ways to do it (Save | Save
/// as…, Save all): the ink act and, past a hairline, a narrow half with a
/// chevron that drops [actions] on the look's panel. Each half is its own
/// Tab stop and target (the chevron named by [menuLabel]); the menu walks
/// with the arrows and closes on Escape, focus going back to the chevron.
/// ui_core's [RawSplitButton] is the behaviour.
///
/// ```dart
/// FrostedSplitButton(label: Text('Save'), onPressed: save, actions: [FrostedSplitAction(label: Text('Save as…'), onPressed: saveAs), FrostedSplitAction(label: Text('Save all'), onPressed: saveAll)])
/// ```
class FrostedSplitButton extends StatelessWidget {
  /// A split button saying [label], its menu holding [actions].
  const FrostedSplitButton({
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.glass = false,
    this.style,
    super.key,
  });

  /// The main half's words.
  final Widget label;

  /// What the main half does; null disables it.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<FrostedSplitAction> actions;

  /// What a screen reader calls the chevron and the menu it opens: what the
  /// menu offers, as "Save options". Null says "More options" in the
  /// reader's language (ui_core's words).
  final String? menuLabel;

  /// Whether both halves stand on the glass (a quieter act) in place of
  /// the text colour.
  final bool glass;

  /// This part's style, over the theme's `components.splitButton`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.splitButton],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // Its menu tells a key's opening from a pointer's (FrostedMenuWake).
    FrostedLastInput.watch();
    final t = context.frostedTheme;
    final height = frostedGrownHeight(
      context,
      t.controlHeights.atDensity(t.density).medium,
      t.textTheme.labelLarge,
    );
    final radius = Radius.circular(height / 2);
    final ink = glass ? t.colorScheme.textPrimary : t.colorScheme.onButton;
    // Each half answers the touch target (the floor, 40): the chevron's
    // half is drawn that wide, and both reach above and below the button.
    final target = FrostedBreakpoints.hitTargetOf(context);
    final reach = math.max(height, target);
    return RawSplitButton(
      label: frostedPlainText(label) ?? '',
      onPressed: onPressed,
      menuLabel: menuLabel,
      // Frosted's rows follow a moving pointer (FrostedPanelRow, woken by
      // FrostedMenuWake), as the menu bar's: ui_core's follow would light the
      // row a key-opened menu appears under.
      highlightFollowsPointer: false,
      minimumSize: Size(height, height),
      actions: [
        for (final a in actions)
          RawSplitAction(
            label: frostedPlainText(a.label) ?? '',
            onPressed: a.onPressed,
          ),
      ],
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          main,
          SizedBox(
            width: FrostedStrokes.hairline,
            height: height,
            child: ColoredBox(
              color: glass
                  ? t.colorScheme.border
                  : t.colorScheme.onButton.withValues(alpha: .24),
            ),
          ),
          toggle,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
        final main = part == RawSplitPart.main;
        final pressed = states.contains(WidgetState.pressed);
        final off = states.contains(WidgetState.disabled);
        final corners = Directionality.of(context) == TextDirection.ltr
            ? (main
                  ? BorderRadius.horizontal(left: radius)
                  : BorderRadius.horizontal(right: radius))
            : (main
                  ? BorderRadius.horizontal(right: radius)
                  : BorderRadius.horizontal(left: radius));
        // An app's outline for the button: each half takes it on its outer
        // end, the join square, so the halves read as one outline.
        final cut =
            FrostedStyleLayers(
              style,
              t.components.splitButton,
              const <WidgetState>{},
              t,
            ).within(
              FrostedCorners.full,
              own: 0,
              by: 0,
              starts: main,
              ends: !main,
              height: height,
              direction: Directionality.of(context),
            );
        final face = SizedBox(
          height: height,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: corners,
            shape: cut,
            color: glass
                ? frostedWash(
                    context,
                    pressed || open ? t.glass.fill : t.glass.fillHigh,
                  )
                : null,
            gradients: glass ? const <Gradient>[] : [t.colorScheme.buttonFill],
            sheen: glass ? null : t.colorScheme.buttonSheen,
            ring: glass ? t.glass.edge : null,
            shadows: glass ? const <BoxShadow>[] : t.shadows.button,
            overlayColor: !glass && (pressed || open)
                ? t.colorScheme.onButton.withValues(alpha: .12)
                : null,
            padding: EdgeInsets.symmetric(
              horizontal: main
                  ? FrostedChromeMetrics.buttonInset
                  : FrostedSpacing.s12,
            ),
            child: Center(
              widthFactor: 1,
              child: main
                  ? frostedText(
                      context,
                      label,
                      t.textTheme.labelLarge.semibold.c(ink),
                      cap: true,
                    )
                  : FrostedGlyph(
                      open ? RawGlyph.collapse : RawGlyph.expand,
                      size: FrostedIconSize.i18,
                      color: ink,
                    ),
            ),
          ),
        );
        final shown = FrostedDim(off: off, child: face);
        return SizedBox(
          height: reach,
          child: Center(
            widthFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: target),
              // The ring follows the half's own outline: round at its
              // outer end, square at the divider.
              child: frostedRingFor(
                states,
                shown,
                shape: cut ?? RoundedRectangleBorder(borderRadius: corners),
              ),
            ),
          ),
        );
      },
      itemBuilder: (context, action, states) => SizedBox(
        width:
            FrostedChromeMetrics.menuWidth - 2 * FrostedChromeMetrics.menuInset,
        child: FrostedPanelRow(
          label: Text(action.label),
          states: states,
          checkable: false,
          followsPointer: true,
        ),
      ),
      surfaceBuilder: (context, info, items) => FrostedPanel(
        presence: info.animation,
        child: FrostedMenuWake(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedChromeMetrics.menuItemsGap,
            children: items,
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<FrostedSplitAction>('actions', actions))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null))
      ..add(FlagProperty('glass', value: glass, ifTrue: 'glass'));
  }
}

/// One way a [FrostedSplitButton]'s menu offers to do it.
@immutable
class FrostedSplitAction {
  /// An action saying [label].
  const FrostedSplitAction({required this.label, required this.onPressed});

  /// The row's words.
  final Widget label;

  /// What it does; null disables the row, as ui_core's [RawSplitAction].
  final VoidCallback? onPressed;
}
