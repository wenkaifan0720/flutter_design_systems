import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawComboboxField, RawTagDetails, RawTagInput, rawReduceMotionOf;

import 'field_error.dart';
import 'fields.dart'
    show GlassTextField, GlassTextFieldStyle, PartOfField, fieldStyleOf;
import 'glass.dart';
import 'hover.dart' show presentsAsDesktop;
import 'return_presses.dart';
import 'sizes.dart';
import 'suggestions.dart';
import 'tones.dart';
import 'ramp.dart';

// A tag's grey on a phone or an iPad: Apple's, and with more contrast deeper.
const _grey = Tones(
  Color(0xFF8C8C91),
  Color(0xFF9E9EA3),
  Color(0xFF48484A),
  Color(0xFF48484A),
);
// Marked to be removed: darker in the light, lighter in the dark (its words black then).
const _greyMarked = Tones(
  Color(0xFF2C2C2E),
  Color(0xFFAEAEB2),
  Color(0xFF1C1C1E),
  Color(0xFFD1D1D6),
);
const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

String _words(Object value) => value.toString();

/// Values chosen as tags inside a text field that suggests more as it is typed in, as the tokens of Apple's search field and of AppKit's
/// token field.
///
/// On a phone or an iPad a tag is grey with white words, as iOS's tokens are; with a Mac's sizes ([GlassDevice]) it is tinted with the accent
/// and has the page's ink, in a white box with a line that has the accent's ring while it has the keyboard, as AppKit's. The tags stand in
/// one line before the words being typed and slide sideways when there are more than fit. What is typed brings up [options] that contain it
/// in a list under the field, Apple's for each ([GlassComboBox] has the same); Enter or a tap takes one, and [onCreate] makes a tag of other
/// words (on Enter, or a comma). On a phone or an iPad Backspace on an empty field marks the last tag and a second removes
/// it, as iOS's tokens do; with a Mac's sizes one Backspace removes it, as AppKit's token field does. Left at the field's start marks the
/// last tag, Backspace or Delete removes a marked tag, and Right or Escape go back to the words. A tap or a click marks a tag; a tag a finger marked shows a cross, and a
/// second tap removes it. A screen reader hears each tag, with an action that removes it. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassTagInput<String>(
///   values: places,
///   onChanged: (values) => setState(() => places = values),
///   options: const ['Lisbon', 'Lagos', 'Porto'],
///   onCreate: (text) => text,
///   hintText: 'Places',
/// )
/// ```
class GlassTagInput<T extends Object> extends StatefulWidget {
  /// Creates a tag input.
  const GlassTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.labelOf = _words,
    this.iconOf,
    this.onCreate,
    this.hintText,
    this.maxTags,
    this.fieldStyle,
    this.semanticLabel,
    this.errorText,
    this.brightness,
  });

  /// The values chosen, in order.
  final List<T> values;

  /// Called with the new list when a tag is added or removed; null: it can't be used, and is faint.
  final ValueChanged<List<T>>? onChanged;

  /// What typing suggests, less what is chosen: those whose words contain what is typed.
  final Iterable<T> options;

  /// A value's words, on its tag and in the list.
  final String Function(T value) labelOf;

  /// A small mark before a value's words, on its tag and in the list; null: none.
  final Widget? Function(T value)? iconOf;

  /// Makes a value of words typed that no suggestion is, or null to refuse them; when null only suggestions are taken.
  final T? Function(String text)? onCreate;

  /// Words shown while there are no tags and nothing is typed.
  final String? hintText;

  /// The most tags it takes; null for no limit.
  final int? maxTags;

  /// The field round the tags: a white box with a line with a Mac's sizes and a soft grey capsule elsewhere when null; or as asked, also a
  /// capsule of glass or no box.
  final GlassTextFieldStyle? fieldStyle;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What is wrong with the tags, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassTagInput<T>> createState() => _GlassTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(IntProperty('maxTags', maxTags, defaultValue: null))
      ..add(EnumProperty('fieldStyle', fieldStyle, defaultValue: null));
  }
}

class _GlassTagInputState<T extends Object> extends State<GlassTagInput<T>> {
  // The suggestions the list shows now: a phone's list draws a hairline above each but the first.
  List<T> _shown = const [];

  @override
  Widget build(BuildContext context) {
    final on = widget.onChanged != null,
        kind = SuggestionKind.of(context),
        style = fieldStyleOf(context, widget.fieldStyle);
    final icons =
        widget.iconOf != null &&
        widget.options.any((o) => widget.iconOf!(o) != null);
    return FieldWithError(
      errorText: widget.errorText,
      enabled: on,
      style: style,
      brightness: widget.brightness,
      child: RawTagInput<T>(
        values: widget.values,
        onChanged: widget.onChanged ?? (_) {},
        search: (query) {
          final q = query.trim().toLowerCase();
          if (q.isEmpty || !on) return _shown = const [];
          return _shown = [
            for (final o in widget.options)
              if (!widget.values.contains(o) &&
                  widget.labelOf(o).toLowerCase().contains(q))
                o,
          ];
        },
        displayStringForOption: widget.labelOf,
        onCreate: on ? widget.onCreate : null,
        maxTags: widget.maxTags,
        // A pointer moves the list's mark as in a menu; a finger marks only the row it presses.
        highlightFollowsPointer: presentsAsDesktop(context),
        layoutBuilder: (context, tags, entry) =>
            _Tags(tags: tags, child: entry),
        fieldBuilder: (context, field) => _Entry(
          field: field,
          removeLast: on && widget.values.isNotEmpty && macSizesAt(context)
              ? () => widget.onChanged!([...widget.values]..removeLast())
              : null,
          hintText: widget.values.isEmpty ? widget.hintText : null,
          enabled: on,
          fieldStyle: style,
          semanticLabel: widget.semanticLabel,
          brightness: widget.brightness,
          hasError: widget.errorText != null,
        ),
        tagBuilder: (context, value, tag) => _Tag(
          label: widget.labelOf(value),
          icon: widget.iconOf?.call(value),
          tag: tag,
          boxed: style == GlassTextFieldStyle.bordered,
          enabled: on,
          brightness: widget.brightness,
        ),
        optionBuilder: (context, option, states) => SuggestionRow(
          kind: kind,
          label: widget.labelOf(option),
          icon: widget.iconOf?.call(option),
          icons: icons,
          states: states,
          first: _shown.isNotEmpty && identical(_shown.first, option),
          brightness: widget.brightness,
        ),
        surfaceBuilder: (context, list) => SuggestionPanel(
          kind: kind,
          list: list,
          brightness: widget.brightness,
        ),
      ),
    );
  }
}

// The tags, for the field to lay before its words.
class _Tags extends InheritedWidget {
  const _Tags({required this.tags, required super.child});

  final List<Widget> tags;

  @override
  bool updateShouldNotify(_Tags old) => !listEquals(old.tags, tags);
}

// The field with the tags in one line before its words, the line no wider than leaves room to type.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.field,
    required this.removeLast,
    required this.hintText,
    required this.enabled,
    required this.fieldStyle,
    required this.semanticLabel,
    required this.brightness,
    required this.hasError,
  });

  final RawComboboxField field;
  // Removes the last tag at one Backspace on an empty field, with a Mac's sizes; null: Backspace marks it first.
  final VoidCallback? removeLast;
  final String? hintText;
  final bool enabled;
  final GlassTextFieldStyle fieldStyle;
  final String? semanticLabel;
  final Brightness? brightness;
  // With one the entry has a node that says it, which the text field joins; without one the text field has its own.
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final tags =
        context.dependOnInheritedWidgetOfExactType<_Tags>()?.tags ?? const [];
    final desk = macSizesAt(context), scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, room) {
        // The field's own room beside its words, 8 between the tags and them, and the room a few letters need.
        final beside = fieldStyle == GlassTextFieldStyle.bordered
            ? 16.0
            : desk
            ? 24.0
            : 32.0;
        final line = room.maxWidth.isFinite
            ? math.max(
                0.0,
                room.maxWidth - beside - 8 - scaler.scale(desk ? 48 : 64),
              )
            : double.infinity;
        // Return takes the line that is marked, or makes a tag of the letters typed.
        final entry = ListenableBuilder(
          listenable: field.controller,
          builder: (context, entry) => ReturnField(
            keeps: field.isOpen || field.controller.text.isNotEmpty,
            child: entry!,
          ),
          child: GlassTextField(
            controller: field.controller,
            focusNode: field.focusNode,
            onEditingComplete: field.submit,
            hintText: hintText,
            enabled: enabled,
            fieldStyle: fieldStyle,
            semanticLabel: semanticLabel,
            brightness: brightness,
            textInputAction: TextInputAction.done,
            leading: tags.isEmpty
                ? null
                : ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: line),
                    child: _Strip(spacing: desk ? 6 : 4, tags: tags),
                  ),
          ),
        );
        final remove = removeLast;
        // Without a tag too: a field that is built anew under it loses the keyboard.
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: (node, event) {
            if (remove == null ||
                event is KeyUpEvent ||
                event.logicalKey != LogicalKeyboardKey.backspace ||
                field.controller.text.isNotEmpty) {
              return KeyEventResult.ignored;
            }
            remove();
            return KeyEventResult.handled;
          },
          child: PartOfField(isPart: hasError, child: entry),
        );
      },
    );
  }
}

// The tags in one line, the latest in sight: the earliest slide off the start, where they fade, and come back as the keyboard marks them.
class _Strip extends StatefulWidget {
  const _Strip({required this.spacing, required this.tags});

  final double spacing;
  final List<Widget> tags;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _scroll = ScrollController();
  // Keeps the line, and where it is scrolled to, as the fade comes and goes round it.
  final _line = GlobalKey();
  // Whether tags lie past the start.
  bool _hidden = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _measure(ScrollMetrics metrics) {
    // The list is reversed: what lies past the start is after its end.
    final hidden = metrics.extentAfter > .5;
    if (hidden != _hidden) setState(() => _hidden = hidden);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final strip = NotificationListener<ScrollMetricsNotification>(
      key: _line,
      onNotification: (n) => _measure(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _measure(n.metrics),
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: widget.spacing,
            children: widget.tags,
          ),
        ),
      ),
    );
    if (!_hidden) return strip;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (box) => GlassLinearGradient(
        begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
        end: rtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: const [Color(0x00000000), Color(0xFF000000)],
        stops: [0, math.min(1.0, 16 / box.width)],
      ).createShader(box),
      child: strip,
    );
  }
}

// A tag: on a phone or an iPad grey and rounded by 6, 24 high at 17 points, as iOS's tokens; with a Mac's sizes tinted with the accent, 18
// high and rounded by 4. Marked, it is darker (in the dark lighter), or on a Mac the accent itself.
class _Tag extends StatefulWidget {
  const _Tag({
    required this.label,
    required this.icon,
    required this.tag,
    required this.boxed,
    required this.enabled,
    required this.brightness,
  });

  final String label;
  final Widget? icon;
  final RawTagDetails tag;
  // Whether it lies in a box with a line: with a Mac's sizes no taller than its words, as AppKit's tokens in a box of 24.
  final bool boxed;
  final bool enabled;
  final Brightness? brightness;

  @override
  State<_Tag> createState() => _TagState();
}

class _TagState extends State<_Tag> {
  // Whether a finger marked it: a second tap removes it then, and a cross says so.
  bool _byTouch = false;
  PointerDeviceKind? _kind;

  @override
  void didUpdateWidget(_Tag old) {
    super.didUpdateWidget(old);
    if (!widget.tag.focused) _byTouch = false;
    // A tag the keyboard comes to slides into sight in the line of tags; the page round it stays where it is.
    if (widget.tag.focused && !old.tag.focused) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final line = mounted ? Scrollable.maybeOf(context) : null,
            box = mounted ? context.findRenderObject() : null;
        if (line == null || box == null) return;
        // The least move that shows the whole tag, whichever way the line runs.
        final viewport = RenderAbstractViewport.of(box),
            position = line.position,
            a = viewport.getOffsetToReveal(box, 0).offset,
            b = viewport.getOffsetToReveal(box, 1).offset;
        final to = clampDouble(
          clampDouble(position.pixels, math.min(a, b), math.max(a, b)),
          position.minScrollExtent,
          position.maxScrollExtent,
        );
        if (to == position.pixels) return;
        if (rawReduceMotionOf(context)) {
          position.jumpTo(to);
        } else {
          position.animateTo(
            to,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = macSizesAt(context),
        sizes = Sizes.of(context),
        marked = widget.tag.focused,
        touch = marked && _byTouch;
    final size = MediaQuery.textScalerOf(context).scale(sizes.body);
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final Color fill;
        if (desk) {
          fill = marked
              ? accentRow(context, dark, strong)
              : Color.alphaBlend(
                  accentTone(
                    context,
                    dark,
                    strong,
                  ).withValues(alpha: dark > .5 ? .4 : .33),
                  dark > .5 ? const Color(0xFF1C1C1E) : _white,
                );
        } else {
          fill = (marked ? _greyMarked : _grey).at(dark, strong);
        }
        // White, or on an accent and on a marked tag the ink that reads best.
        final light = fill.computeLuminance();
        final ink =
            !desk && !marked || (1.05 / (light + .05)) >= ((light + .05) / .05)
            ? _white
            : _black;
        return MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (details) => _kind = details.kind,
            onTap: !widget.enabled
                ? null
                : () {
                    if (touch) return widget.tag.onDeleted();
                    _byTouch = _kind == PointerDeviceKind.touch;
                    Focus.of(context).requestFocus();
                  },
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: fill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(desk ? 4 : 6)),
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      size * 1.2 +
                      (desk
                          ? widget.boxed
                                ? .4
                                : 2.4
                          : 3.6),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: desk ? 6 : 7),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: sizes.body * .9,
                      color: ink,
                      applyTextScaling: true,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: desk ? 3 : 4,
                      children: [
                        ?widget.icon,
                        Text(
                          widget.label,
                          maxLines: 1,
                          softWrap: false,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontSize: size,
                            height: 1.2,
                            leadingDistribution: TextLeadingDistribution.even,
                            color: ink,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        // With touch, a marked tag shows that a second tap removes it.
                        if (touch)
                          ExcludeSemantics(
                            child: CustomPaint(
                              size: Size.square(size * .55),
                              painter: _Cross(ink),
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
      },
    );
  }
}

class _Cross extends CustomPainter {
  const _Cross(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), paint)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_Cross old) => old.color != color;
}
