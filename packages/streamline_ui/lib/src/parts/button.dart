import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import 'common.dart';

enum _Kind { key, primary, chrome, text }

/// A Streamline button: a key that travels into its bezel when pressed and
/// springs back.
///
/// - The default is a custard catalin key.
/// - [StreamlineButton.primary] is a catalin key in the accent: the one
///   action a screen leads with.
/// - [StreamlineButton.chrome] is a chrome-plated key with an engraved
///   legend.
/// - [StreamlineButton.text] is a flush enamel plate with its legend in the
///   accent.
///
/// A destructive action ([isDestructiveAction]) is the stop key: black
/// bakelite with a red legend. On the page a key has its own chrome bezel; on
/// a card or dialog it sits in a seat cut in the enamel. Keyboard focus
/// lights the lamp behind it: the gap round it glows from below. A mouse
/// pointer over it brings the lamp's reflection, under the pointer.
///
/// ```dart
/// StreamlineButton.primary(
///   onPressed: book,
///   child: const Text('Book seat'),
/// )
/// ```
///
/// {@category Actions}
class StreamlineButton extends StatelessWidget {
  /// A custard catalin key.
  const StreamlineButton({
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
  }) : _kind = _Kind.key;

  /// A catalin key in the accent: the screen's leading action.
  const StreamlineButton.primary({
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
  }) : _kind = _Kind.primary;

  /// A chrome-plated key with its legend engraved in the plate.
  const StreamlineButton.chrome({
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
  }) : _kind = _Kind.chrome;

  /// A flush enamel plate with its legend in the accent: a quiet action.
  const StreamlineButton.text({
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
  }) : _kind = _Kind.text;

  final _Kind _kind;

  /// Called when the button is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// The legend, usually a [Text]; plain words print in capitals.
  final Widget child;

  /// An icon before the legend.
  final Widget? icon;

  /// Whether the action destroys something: the stop key, or a legend in
  /// the error ink on a text button.
  final bool isDestructiveAction;

  /// A shorter key, for toolbars and dense rows.
  final bool small;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

  /// What a screen reader hears instead of the legend.
  final String? semanticLabel;

  /// Reports and drives the button's states.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final key = RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states, _) => _Key(
        kind: _kind,
        states: states,
        icon: icon,
        destructive: isDestructiveAction,
        small: small,
        child: child,
      ),
    );
    // A small key stands 36 tall; a finger reaches it over the floor.
    return small ? RawTapTargetPadding(child: key) : key;
  }
}

RRect _shape(Size s) => rr(Offset.zero & s, keyCorner(s.height));

class _Key extends StatelessWidget {
  const _Key({
    required this.kind,
    required this.states,
    required this.icon,
    required this.destructive,
    required this.small,
    required this.child,
  });

  final _Kind kind;
  final Set<WidgetState> states;
  final Widget? icon;
  final bool destructive;
  final bool small;
  final Widget child;

  /// How far down its line the legend's letters reach, of 1: capitals stand on
  /// the baseline, other letters and scripts hang below it.
  double _foot(BuildContext context) {
    final words = switch (child) {
      Text(:final data?) => Metal.of(
        context,
      ).theme.textTheme.caps(data, Localizations.maybeLocaleOf(context)),
      _ => '',
    };
    final capitals =
        words == words.toUpperCase() && words != words.toLowerCase();
    return capitals ? 0.885 : 1;
  }

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final seated = streamlineSeated(context, StreamlineButton);
    final (base, ink) = switch (kind) {
      _Kind.key || _Kind.primary when destructive => (c.stop, c.stopLegend),
      _Kind.primary => (c.accent, c.onAccent),
      _Kind.key => (c.neutral, c.onNeutral),
      _Kind.chrome => (c.neutral, destructive ? c.error : c.engraved),
      _Kind.text => (c.enamel, destructive ? c.error : c.accent),
    };
    // A key that takes no press: its legend sinks toward its face, so it
    // reads as unavailable by day as by night.
    final off = states.contains(WidgetState.disabled);
    final style = kind == _Kind.chrome
        ? m.engraved(size: small ? 12.5 : null)
        : theme.textTheme.legend.copyWith(
            color: off ? Color.lerp(ink, base, m.night ? 0 : 0.55)! : ink,
            fontSize: small ? 12.5 : null,
          );
    final height = small ? 36.0 : 46.0;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          IconTheme.merge(
            data: IconThemeData(color: style.color, size: small ? 16 : 18),
            child: icon!,
          ),
          const Gap(8),
        ],
        // Two lines where one is too narrow, before any letter is cut.
        Flexible(child: legendOf(context, child, style, maxLines: 2)),
      ],
    );
    final (MetalPaint paint, double Function(PV) travel) = switch (kind) {
      _Kind.chrome => (
        (cv, s, v) => m.chromeKey(cv, _shape(s), v),
        Metal.plateTravel,
      ),
      _Kind.text => (
        (cv, s, v) => m.flush(cv, _shape(s), v),
        (v) => 1.2 * v.press,
      ),
      _ => (
        (cv, s, v) {
          final face = m.frame(
            cv,
            _shape(s),
            small ? 3 : 3.6,
            seated,
            focus: v.focus,
          );
          m.catalin(cv, face, base, v);
        },
        (v) => 1.6 * v.press,
      ),
    };
    // At least 48 square to lay out (a small key 36, grown to the finger
    // floor by its caller), and as tall as its words need; the key stands
    // centred in that height and fills any width it is given, as a column's
    // or a pair's.
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: small ? 36 : 48),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: small ? 0 : 1),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: MetalPart(
            states: states,
            paint: paint,
            travel: travel,
            // The ends narrow to 10 (a small key's 8) before the legend
            // takes a second line.
            child: _Ends(
              most: kind == _Kind.text ? (small ? 12 : 18) : (small ? 16 : 22),
              least: small ? 8 : 10,
              vertical: legendRoom / 2,
              child: kind == _Kind.chrome
                  ? _AboveHorizon(letters: _foot(context), child: row)
                  : Center(widthFactor: 1, heightFactor: 1, child: row),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centres a legend engraved in chrome, or where a tall one's foot would
/// reach the dark under the chrome's horizon, stands it over that on a deeper
/// key.
class _AboveHorizon extends SingleChildRenderObjectWidget {
  const _AboveHorizon({required this.letters, required super.child});

  /// How far down its line a letter reaches, of 1.
  final double letters;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAboveHorizon(letters);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAboveHorizon renderObject,
  ) => renderObject.letters = letters;
}

class _RenderAboveHorizon extends RenderShiftedBox {
  _RenderAboveHorizon(this._letters) : super(null);

  double _letters;
  set letters(double v) {
    if (v == _letters) return;
    _letters = v;
    markNeedsLayout();
  }

  // How far down the plate it is light enough to read them on.
  static const double _light = 0.68;

  /// The room a legend [h] tall needs: its letters' foot in the light, in a
  /// plate that keeps half [legendRoom] more over and under.
  double _room(double h) =>
      math.max(h, (legendRoom / 2 + _letters * h) / _light - legendRoom);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _room(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _room(super.computeMaxIntrinsicHeight(width));

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(Size(child.width, _room(child.height)));

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(
    constraints,
    child?.getDryLayout(constraints.loosen()) ?? Size.zero,
  );

  @override
  void performLayout() {
    final c = child!;
    c.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, c.size);
    final centred = (size.height - c.size.height) / 2;
    final lit =
        _light * (size.height + legendRoom) -
        legendRoom / 2 -
        _letters * c.size.height;
    (c.parentData! as BoxParentData).offset = Offset(
      (size.width - c.size.width) / 2,
      math.max(0, math.min(centred, lit)),
    );
  }
}

/// A round Streamline key with an icon: catalin in a chrome bezel, or a
/// flush enamel plate ([flat]) for toolbars and dense rows.
///
/// ```dart
/// StreamlineIconButton(
///   icon: const StreamlineIcon(StreamlineIcons.search),
///   semanticLabel: 'Search',
///   onPressed: search,
/// )
/// ```
///
/// {@category Actions}
class StreamlineIconButton extends StatelessWidget {
  /// A round key showing [icon].
  const StreamlineIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.onLongPress,
    this.primary = false,
    this.flat = false,
    this.small = false,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// The icon, usually a [StreamlineIcon].
  final Widget icon;

  /// Called when pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// What a screen reader hears: give one, since an icon has no words.
  final String? semanticLabel;

  /// A key in the accent rather than custard.
  final bool primary;

  /// A flush enamel plate rather than a catalin key.
  final bool flat;

  /// 36 rather than 44 across.
  final bool small;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when first shown.
  final bool autofocus;

  /// Reports and drives the button's states.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final c = m.colors;
    final size = small ? 36.0 : 44.0;
    final base = primary ? c.accent : c.neutral;
    final ink = flat
        ? (primary ? c.accent : c.ink)
        : (primary ? c.onAccent : c.onNeutral);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      minimumSize: const Size.square(48),
      builder: (context, states, _) {
        final seated = streamlineSeated(context, StreamlineIconButton);
        return SizedBox.square(
          dimension: size,
          child: MetalPart(
            states: states,
            paint: flat
                ? (cv, s, v) => m.flush(cv, stadium(Offset.zero & s), v)
                : (cv, s, v) {
                    final face = m.frame(
                      cv,
                      stadium(Offset.zero & s),
                      3.2,
                      seated,
                      focus: v.focus,
                    );
                    m.catalin(cv, face, base, v);
                  },
            travel: (v) => (flat ? 1.2 : 1.6) * v.press,
            child: Center(
              child: KeyIcon(
                size: size * 0.48,
                most: size * 0.6,
                color: ink,
                child: icon,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// [child] with [most] room at either end, the room narrowing to [least]
/// before [child] has to wrap, and [vertical] above and below.
class _Ends extends SingleChildRenderObjectWidget {
  const _Ends({
    required this.most,
    required this.least,
    required this.vertical,
    super.child,
  });

  final double most;
  final double least;
  final double vertical;

  @override
  _RenderEnds createRenderObject(BuildContext context) =>
      _RenderEnds(most, least, vertical);

  @override
  void updateRenderObject(BuildContext context, _RenderEnds renderObject) {
    renderObject
      ..most = most
      ..least = least
      ..vertical = vertical;
  }
}

class _RenderEnds extends RenderShiftedBox {
  _RenderEnds(this._most, this._least, this._vertical) : super(null);

  double _most;
  set most(double value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  double _vertical;
  set vertical(double value) {
    if (value == _vertical) return;
    _vertical = value;
    markNeedsLayout();
  }

  // Each end: [_most] while the child's one line fits between them, less
  // as the width closes in, never under [_least].
  double _end(BoxConstraints constraints) {
    final c = child;
    if (c == null || !constraints.hasBoundedWidth) return _most;
    final line = c.getMaxIntrinsicWidth(double.infinity);
    return ((constraints.maxWidth - line) / 2).clamp(_least, _most);
  }

  EdgeInsets _room(BoxConstraints constraints) =>
      EdgeInsets.symmetric(horizontal: _end(constraints), vertical: _vertical);

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(math.max(0, height - 2 * _vertical)) ?? 0) +
      2 * _least;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(math.max(0, height - 2 * _vertical)) ?? 0) +
      2 * _most;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(math.max(0, width - 2 * _least)) ?? 0) +
      2 * _vertical;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(math.max(0, width - 2 * _least)) ?? 0) +
      2 * _vertical;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final room = _room(constraints);
    final inner = child?.getDryLayout(constraints.deflate(room)) ?? Size.zero;
    return constraints.constrain(
      Size(inner.width + room.horizontal, inner.height + room.vertical),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final room = _room(constraints);
    final b = child?.getDryBaseline(constraints.deflate(room), baseline);
    return b == null ? null : b + room.top;
  }

  @override
  void performLayout() {
    final room = _room(constraints);
    final c = child;
    if (c == null) {
      size = constraints.constrain(Size(room.horizontal, room.vertical));
      return;
    }
    c.layout(constraints.deflate(room), parentUsesSize: true);
    (c.parentData! as BoxParentData).offset = Offset(room.left, room.top);
    size = constraints.constrain(
      Size(c.size.width + room.horizontal, c.size.height + room.vertical),
    );
  }
}
