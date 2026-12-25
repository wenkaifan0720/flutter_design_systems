import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette, RawSegmentedButton;

import 'bar.dart' show inGlassBar;
import 'faint.dart';
import 'glass.dart';
import 'reach.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'tones.dart';
import 'whole.dart';

/// A few side by side in a trough, of which any number can be on, as a toolbar's bold, italic and underline: a press turns one on or off.
///
/// One that is on lies on the accent ([GlassScope]) with its words white, as on a Mac's segmented control that lets several be chosen and on
/// Apple's toggle buttons. A press dims the place, and turns it on or off when it is let go; a pointer over it changes nothing. All places
/// are of one width, that of the widest one's words, and it is as high as a [GlassSegmentedControl]: 32, with a Mac's sizes ([GlassSizes])
/// 28, and 36 in a bar. Tab reaches it once; the arrows go from place to place and Space or Enter turns one on or off. A screen reader hears
/// each place as a button that is selected or not. Needs a [GlassScope] above it.
///
/// Its trough lets the page through. Over a photograph set [trackColor] and [color], or put it on glass, so that its words can be read.
///
/// ```dart
/// GlassToggleGroup<Format>(
///   values: format,
///   onChanged: (values) => setState(() => format = values),
///   semanticLabels: const {Format.bold: 'Bold', Format.italic: 'Italic'},
///   children: const {Format.bold: Text('B'), Format.italic: Text('I')},
/// )
/// ```
class GlassToggleGroup<T extends Object> extends StatefulWidget {
  /// Creates a toggle group.
  const GlassToggleGroup({
    super.key,
    required this.values,
    required this.onChanged,
    required this.children,
    this.semanticLabels,
    this.color,
    this.trackColor,
    this.brightness,
    this.semanticLabel,
  });

  /// The ones that are on, keys of [children].
  final Set<T> values;

  /// Called with the ones that are on after a finger, a key or a screen reader turns one on or off. It is faint and doesn't answer when null.
  final ValueChanged<Set<T>>? onChanged;

  /// What there is to turn on, in this order, and how it looks: a word or a small icon. Each is built more than once, so that none may have a
  /// [GlobalKey].
  final Map<T, Widget> children;

  /// What a screen reader calls each, where its child shows no words that say it (an icon, a letter in bold); the child's words when null.
  final Map<T, String>? semanticLabels;

  /// What one that is on lies on; when null the accent, made as much deeper as white words need to read on it at 4.5:1. Its words are white,
  /// or black where black reads better on it.
  final Color? color;

  /// The trough; a soft grey when null.
  final Color? trackColor;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  @override
  State<GlassToggleGroup<T>> createState() => _GlassToggleGroupState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(IterableProperty('children', children.keys))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('trackColor', trackColor, defaultValue: null));
  }
}

class _GlassToggleGroupState<T extends Object>
    extends State<GlassToggleGroup<T>> {
  final _words = WordGroup();

  // The segmented control's trough.
  static const _trough = Tones(
    Color(0x1F767680),
    Color(0x3D767680),
    Color(0x33767680),
    Color(0x52767680),
  );
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  // How far the mark of one that is on lies inside its place, as the segmented control's does.
  static const _inset = 2.0;

  // What a place keeps free round its words, as the segmented control's.
  static EdgeInsets _room({required bool bar}) =>
      EdgeInsets.symmetric(horizontal: bar ? 16 : 8, vertical: 6);

  Widget _place(
    BuildContext context,
    T value, {
    required bool on,
    required bool pressed,
    required bool focused,
    required bool bar,
    required Color fill,
    required Color ink,
    required bool still,
  }) {
    final onInk =
        RawPalette.contrastRatio(_white, fill) >=
            RawPalette.contrastRatio(_black, fill)
        ? _white
        : _black;
    Widget look({required bool on}) => DefaultTextStyle.merge(
      style: TextStyle(
        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
        color: on ? onInk : ink,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: on ? onInk : ink),
        child: widget.children[value]!,
      ),
    );
    final seconds = still ? 0.0 : .2;
    return Eased(
      // Held, it dims as a segment does.
      to: pressed ? .27 : 1,
      seconds: still
          ? 0
          : pressed
          ? .47
          : .2,
      curve: Curves.easeOut,
      builder: (context, share, child) => Opacity(opacity: share, child: child),
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Eased(
          to: on ? 1 : 0,
          seconds: seconds,
          curve: Curves.easeInOut,
          builder: (context, shown, child) => DecoratedBox(
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: fill.withValues(alpha: fill.a * shown),
            ),
            child: child,
          ),
          child: Ring(
            shown: focused,
            child: Padding(
              padding: _room(bar: bar) - const EdgeInsets.all(_inset),
              child: Center(
                child: WholeWords(
                  group: _words,
                  // On, the words are wider; there is room for that on every place.
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Visibility.maintain(
                        visible: false,
                        child: ExcludeSemantics(child: look(on: !on)),
                      ),
                      look(on: on),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.children.keys.toList(),
        change = widget.onChanged,
        sizes = Sizes.of(context),
        bar = GlassSizes.isDesktopOf(context) && inGlassBar(context),
        still = Moves.of(context) == Moves.none;
    assert(values.isNotEmpty, 'There must be something to turn on.');
    assert(
      widget.values.every(values.contains),
      'The values must be keys of the children.',
    );
    // A place at least as wide as a key, so that a single letter or icon has room for a finger.
    final least = GlassSizes.isDesktopOf(context) && !bar
        ? sizes.segments
        : sizes.key;
    return Reach(
      child: Faint(
        off: change == null,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: values.length * least),
          child: WordRoom(
            group: _words,
            count: values.length,
            beside: _room(bar: bar).horizontal,
            // In a Mac's bar as high as the keys beside it.
            height: bar ? sizes.key : sizes.segments,
            child: TonesChange(
              brightness: widget.brightness,
              builder: (context, dark, strong) {
                final ink = Color.lerp(_black, _white, dark)!,
                    fill =
                        widget.color ??
                        // 4.5:1 and a little more, which rounding to whole levels on the screen takes back.
                        RawPalette.readableTone(
                          accentUnderWhite(context, dark, strong),
                          on: const [_white],
                          ratio: 4.6,
                        );
                return DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: widget.trackColor ?? _trough.at(dark, strong),
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: 13,
                      color: ink,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: 17,
                        color: ink,
                        applyTextScaling: true,
                      ),
                      child: RawSegmentedButton<T>(
                        options: values,
                        selected: widget.values,
                        multiSelectionEnabled: true,
                        emptySelectionAllowed: true,
                        onSelectionChanged: change,
                        labelOf: widget.semanticLabels == null
                            ? null
                            : (value) =>
                                  widget.semanticLabels![value] ?? '$value',
                        semanticLabel: widget.semanticLabel,
                        minimumSize: Size.zero,
                        layoutBuilder: (context, places) => Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final place in places) Expanded(child: place),
                          ],
                        ),
                        itemBuilder: (context, value, states) => _place(
                          context,
                          value,
                          on: states.contains(WidgetState.selected),
                          pressed: states.contains(WidgetState.pressed),
                          focused: states.contains(WidgetState.focused),
                          bar: bar,
                          fill: fill,
                          ink: ink,
                          still: still,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
