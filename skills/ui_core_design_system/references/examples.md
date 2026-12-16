# Examples from published designs

Excerpts from three published designs on ui_core, each a different material
(the rest, and pictures, on pub.dev):

- [brutal_ui](https://pub.dev/packages/brutal_ui): hard blocks, hard offset
  shadows, no blur.
- [neumorphism_ui](https://pub.dev/packages/neumorphism_ui): soft surfaces
  extruded from their ground, lit from the top start; focus raises a part.
- [minimal_ui](https://pub.dev/packages/minimal_ui): quiet cards on hairlines,
  ink for state.

Each excerpt is quoted from the file named above it; `// ...` marks lines
left out.

## A button: behaviour from ui_core, face from the design (brutal_ui)

<!-- source: brutal_ui/lib/src/brutal/button.dart -->
```dart
return RawButton(
  mouseCursor: brutalCursor(
    _buttonLayers(theme, _kind, isDestructiveAction, style),
  ),
  onPressed: busy && onPressed != null ? _stay : onPressed,
  onLongPress: busy ? null : onLongPress,
  focusNode: focusNode,
  autofocus: autofocus,
  semanticValue: busy ? BrutalLocalizations.of(context).busyLabel : null,
  builder: (context, states, _) {
    final layered = RawStyleOf(
      _buttonLayers(theme, _kind, isDestructiveAction, style),
      states,
    );
    final face = _face(theme, states);
    final text = _kind == _ButtonKind.text;
    // Held down, a text button turns over: its rule rises behind its
    // words, which take the other ink.
    final held =
        text &&
        states.contains(WidgetState.pressed) &&
        !states.contains(WidgetState.disabled);
// ...
    final least = layered.minimumSize ?? Size(0, theme.controlHeight);
    final minimum = Size(
      least.width,
      brutalGrownHeight(context, least.height),
    );
    final words = DefaultTextStyle.merge(
      // The face's words: the label's own colour is ink, which on
      // signal by night would be light words on orange.
      style: theme.textTheme.label
          .copyWith(
            color: held
                ? theme.colors.onColor(face.foreground)
                : face.foreground,
          )
          .merge(layered.textStyle),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: child is Text
          ? RawCapCenter(
              capHeightFactor: BrutalTheme.of(context).capHeightFactor,
              child: child,
            )
          : child,
    );
// ...
    return brutalTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: brutalBox(layered, minimum),
```

- `RawButton` carries the press, keys, focus and semantics, and the pointer's
  cursor from the style; a busy button keeps its focus and says "busy", in the
  app's language, as its value rather than turning off.
- The builder resolves the style layers for the states, computes one face,
  and draws it. Nothing in it remembers anything.
- A label in words is centred by its capitals (`RawCapCenter`), and the
  control stands at the theme's one control height unless the style asks for
  another, grown by as much as the reader's text grows the body line
  (`brutalGrownHeight`, on ui_core's `RawControlBox.grownHeight`), so a
  button, a field and a select side by side stay one height.
- `brutalTapTarget` puts a `RawTapTargetPadding` round the `ConstrainedBox`:
  it lays the whole part out at the floor, so the hit area and the screen
  reader's box agree.

## A dialog that rises its own way (neumorphism_ui)

<!-- source: neumorphism_ui/lib/src/neumorphism/raised.dart -->
```dart
final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
final carried = _Carried(context, navigator.context);
return navigator.push(
  _NeumorphicDialogRoute<T>(
    barrierColor: neumorphicVeil(carried.theme.colors),
    barrierLabel: closeLabel ?? NeumorphicLocalizations.of(context).close,
    barrierDismissible: barrierDismissible,
    motion: RawMotion.spring(
      dampingRatio: 1,
      stiffness: neumorphicRouteStiffness(carried.theme.motion.raise),
    ),
    builder: (context, details) => carried.wrap(
      // The slab fades in as it rises a step (2.5% of the screen) to its place.
      FadeTransition(
        opacity: details.animation,
        child: SlideTransition(
          position: details.animation.drive(
            Tween(begin: const Offset(0, .025), end: Offset.zero),
          ),
          child: Builder(builder: builder),
        ),
      ),
    ),
  ),
);
```

- `RawModalDialogRoute` (here a subclass) carries the barrier, Escape, back,
  focus trap and focus return; the design gives the veil's colour, the
  spring from its motion tokens, and the transition.
- The opener's themes are carried into the route.
- The barrier's name comes from the design's localizations.

## Focus that raises the surface instead of outlining it (neumorphism_ui)

<!-- source: neumorphism_ui/lib/src/neumorphism/controls.dart -->
```dart
// Keyboard focus lifts the face: never a line, and never sunk, since pressed in means on. The wrapper stays
// in the tree: inserting it only on focus remounts stateful faces and resets their value animations.
final risen = showFocus && states.contains(WidgetState.focused);
// The hollows inside a risen face keep their depth; the wrapper stays in the tree for the same reason.
final content = child == null
    ? null
    : NeumorphicRisenFocus(
        risen: risen,
        // The hollows inside a face that swells keep their depth under the pointer too.
        child: NeumorphicSwellingFace(swells: showFocus, child: child!),
      );
```

- Focus is expressed in the material: a raised part rises further, its
  paired shadows deeper and crisper. A pointer swells it a little off the
  wall in the same light and shade, short of focus: depth, never a tint.
- The focus wrapper stays in the tree whether focused or not: inserting a
  widget on focus would remount the stateful face under it and reset its
  animations.

## A toolbar: one Tab stop from ui_core, the strip from the design (minimal_ui)

`RawToolbar` carries the keys and the group a screen reader hears; the design
draws the strip round the controls. With an `overflowBuilder`, the controls
stand in a `RawToolbarOverflow`, which folds what does not fit into a More
control.

<!-- source: minimal_ui/lib/src/minimal/components/toolbar.dart -->
```dart
return RawToolbar(
  orientation: direction,
  semanticLabel: semanticLabel,
  child: Container(
    padding: const EdgeInsets.all(MinimalControlMetrics.segmentInset),
    decoration: minimalFrame(
      minimalCornersOutline(t, null, RawCorner.small),
      fill: t.card,
      side: BorderSide(color: t.border, width: t.borderWidth),
    ),
    child: overflow == null
// ...
        : RawToolbarOverflow(
            direction: direction,
            spacing: MinimalSpacing.s4,
            overflowBuilder: overflow,
            children: children,
          ),
  ),
);
```
