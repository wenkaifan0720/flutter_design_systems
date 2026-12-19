import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/fonts.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart';
import 'field.dart';
import 'lists.dart';
import 'menus.dart';
import 'rim_scroll.dart';

/// The two ends of a [StreamlineRangeSlider].
///
/// {@category Inputs}
typedef StreamlineRangeValues = RawRangeValues;

/// A range slider: two knurled knobs on one slot, the slot lit between
/// them. Each knob takes focus of its own; arrows move the focused one, and
/// neither passes the other (nor comes nearer than [minGap]).
///
/// ```dart
/// StreamlineRangeSlider(
///   values: const StreamlineRangeValues(8, 18),
///   min: 0,
///   max: 24,
///   divisions: 24,
///   startLabel: 'Earliest',
///   endLabel: 'Latest',
///   onChanged: (v) => setState(() => hours = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineRangeSlider extends StatelessWidget {
  /// A range slider at [values].
  const StreamlineRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
  });

  /// The two ends.
  final StreamlineRangeValues values;

  /// Called as either knob moves; null turns the slider off.
  final ValueChanged<StreamlineRangeValues>? onChanged;

  /// The value at the start.
  final double min;

  /// The value at the end.
  final double max;

  /// Steps the knobs snap to; none when null.
  final int? divisions;

  /// The least the two ends may come apart.
  final double minGap;

  /// Called as a knob is taken.
  final ValueChanged<StreamlineRangeValues>? onChangeStart;

  /// Called as a knob is let go.
  final ValueChanged<StreamlineRangeValues>? onChangeEnd;

  /// What a screen reader calls the start knob.
  final String? startLabel;

  /// What a screen reader calls the end knob.
  final String? endLabel;

  /// How a screen reader says a value.
  final String Function(double value)? semanticFormatterCallback;

  static const double _knob = 13.5;
  static const double _height = 36;
  static const double _thumb = 2 * _knob + 3;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: RawRangeSlider(
      values: values,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      minGap: minGap,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      startLabel: startLabel,
      endLabel: endLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      thumbSize: const Size(_thumb, _height),
      thumbBuilder: (context, index, states) => SizedBox(
        width: _thumb,
        height: _height,
        child: MetalPart(
          states: states,
          paint: (c, s, v) =>
              Metal.of(context)
                  .knurled(c, Offset(s.width / 2, s.height / 2 - 1), _knob, v),
        ),
      ),
      trackBuilder: (context, track) => LayoutBuilder(
        builder: (context, box) {
          // The track's box runs between the knobs' centres at the ends;
          // the slot reaches half a knob past it each way.
          final inner = box.maxWidth;
          final w = inner + _thumb;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          double x(double f) => _thumb / 2 + inner * (rtl ? 1 - f : f);
          return SizedBox(
            width: inner,
            height: _height,
            child: OverflowBox(
              minWidth: w,
              maxWidth: w,
              child: InkPaint(
                size: Size(w, _height),
                painter: _RangePainter(
                  Metal.of(context),
                  streamlineSeated(context, StreamlineRangeSlider),
                  from: x(track.start),
                  to: x(track.end),
                  ticks: divisions != null && divisions! <= 20
                      ? divisions!
                      : 10,
                  enabled: track.enabled,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('start', values.start))
      ..add(DoubleProperty('end', values.end))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(
    this.m,
    this.seated, {
    required this.from,
    required this.to,
    required this.ticks,
    required this.enabled,
  });

  final Metal m;
  final bool seated;
  final double from;
  final double to;
  final int ticks;
  final bool enabled;

  @override
  void paint(Canvas c, Size s) {
    final track = stadium(Rect.fromLTWH(4, s.height / 2 - 6, s.width - 8, 12));
    m.slot(
      c,
      track,
      seated,
      lit: enabled ? 1 : 0.4,
      litFrom: math.min(from, to),
      litTo: math.max(from, to),
    );
    final tick = Paint()
      ..color = withA(m.colors.inkSoft, 0.7)
      ..strokeWidth = 1;
    const inset = StreamlineRangeSlider._thumb / 2;
    for (var i = 0; i <= ticks; i++) {
      final x = lerpDouble(inset, s.width - inset, i / ticks)!;
      final major = ticks.isEven && i % (ticks ~/ 2) == 0;
      c.drawLine(
        Offset(x, s.height - 3),
        Offset(x, s.height - (major ? 0 : 1.5)),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.m != m ||
      old.seated != seated ||
      old.from != from ||
      old.to != to ||
      old.ticks != ticks ||
      old.enabled != enabled;
}

// The window's room above and below a tag field's tags and line: a text
// field's, less what the line takes to stand Streamline's floor high.
const double _tagRoom = 7;

/// A field that gathers words as tags: each tag a small catalin lozenge
/// seated in the window, with a cross that removes it; the [options] that
/// match what is typed show on a menu plate below. Enter, or a separator,
/// turns the words into a tag; Backspace in an empty field takes the last
/// tag away.
///
/// ```dart
/// StreamlineTagInput<String>(
///   label: 'Stops',
///   values: stops,
///   options: stations,
///   onCreate: (words) => words,
///   onChanged: (v) => setState(() => stops = v),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineTagInput<T extends Object> extends StatelessWidget {
  /// A tag field holding [values].
  const StreamlineTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
  });

  static String _words(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// What it suggests.
  final Iterable<T> options;

  /// A tag's words.
  final String Function(T value) displayStringForOption;

  /// Turns typed words into a tag; only [options] may be tags when null.
  final T? Function(String text)? onCreate;

  /// The most tags it takes.
  final int? maxTags;

  /// What ends a tag besides Enter.
  final List<String> separators;

  /// Holds the words being typed.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// A label above it.
  final String? label;

  /// A hint while it has no tags.
  final String? hintText;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // The line's node, for a press on the window round the tags.
    FocusNode? line;
    final error = errorText != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: values,
          onChanged: onChanged,
          options: options,
          displayStringForOption: displayStringForOption,
          onCreate: onCreate,
          maxTags: maxTags,
          separators: separators,
          controller: controller,
          focusNode: focusNode,
          semanticLabel: label,
          fieldBuilder: (context, field) {
            line = field.focusNode;
            // The line stands 36 high at the text's own size, Streamline's
            // floor, the window's room above and below it its own (2 less
            // each side): a finger reaches it, and the field is as high as a
            // text field.
            return RawTapTargetPadding(
              alignment: AlignmentDirectional.centerStart,
              child: FieldList(
                open: field.isOpen,
                child: FieldPane(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: values.isEmpty ? hintText : null,
                  enabled: enabled,
                  onEditingComplete: field.submit,
                  // With the window's own, a field's.
                  air: fieldAir - _tagRoom,
                ),
              ),
            );
          },
          tagBuilder: (context, value, tag) => _Tag(
            label: displayStringForOption(value),
            focused: tag.focused,
            enabled: enabled,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => StreamlineMenuItem(
            label: displayStringForOption(option),
            states: states,
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered),
          ),
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: StreamlineMenuSurface(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: RimScroll(
                  clip: false,
                  rowExtent: menuRowHeight,
                  child: list,
                ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => FieldWindow(
            kind: StreamlineTagInput,
            enabled: enabled,
            error: error,
            onTap: () => line?.requestFocus(),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                12,
                _tagRoom,
                error ? Metal.windowJewelRoom + 6 : 12,
                _tagRoom,
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...tags,
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 96),
                    child: IntrinsicWidth(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: field,
                      ),
                    ),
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
    properties
      ..add(IntProperty('tags', values.length))
      ..add(IntProperty('maxTags', maxTags));
  }
}

/// A tag in a tag field: a small catalin lozenge seated in the window, its
/// cross at its end. Keyboard focus lights the lamp round it.
class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.focused,
    required this.enabled,
    required this.onDeleted,
  });

  final String label;
  final bool focused;
  final bool enabled;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final h = math.max(32.0, scaler.scale(13.5) + 16);
    return SizedBox(
      height: h,
      child: MetalPart(
        states: {
          if (focused) WidgetState.focused,
          if (!enabled) WidgetState.disabled,
        },
        reactive: false,
        paint: (cv, s, v) {
          final face = m.frame(
            cv,
            stadium(Offset.zero & s),
            2.4,
            true,
            focus: v.focus,
          );
          m.catalin(cv, face, c.neutral, v);
        },
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 13, end: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: streamlineScriptStyle(
                    theme.textTheme.label.copyWith(
                      color: c.onNeutral,
                      fontSize: 13.5,
                    ),
                    label,
                  ),
                ),
              ),
              const Gap(2),
              // A screen reader removes a tag with its action: the cross
              // is for the pointer alone.
              MouseRegion(
                cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: enabled ? onDeleted : null,
                  child: SizedBox.square(
                    dimension: h - 6,
                    // The tag's round end, where the cross is, catches the
                    // lamp under the pointer.
                    child: MetalPart(
                      states: const {},
                      reactive: enabled,
                      paint: (cv, s, v) => m.streak(
                        cv,
                        stadium(Offset.zero & s),
                        v,
                        gloss: true,
                      ),
                      child: Center(
                        child: StreamlineIcon(
                          StreamlineIcons.close,
                          size: 14,
                          color: c.onNeutral,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A place to add files: an enamel plate seated in the page, with a key
/// that opens the system's picker (the app's [onPressed]) and the files
/// chosen so far listed below it, each with a key that removes it. An app
/// that takes drops sets [dragging] while a file is over the plate, and the
/// lamp in its corner lights.
///
/// ```dart
/// StreamlineFileUpload(
///   label: 'Receipts',
///   buttonLabel: 'Add files',
///   message: 'PDF or photo, up to 10 MB',
///   files: receipts,
///   onPressed: pick,
///   onRemoved: (i) => setState(() => receipts.removeAt(i)),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineFileUpload extends StatelessWidget {
  /// A file plate.
  const StreamlineFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.label,
    this.message,
    this.helperText,
    this.errorText,
    this.dragging = false,
  });

  /// Opens the picker; null turns the plate off.
  final VoidCallback? onPressed;

  /// The key's legend.
  final String buttonLabel;

  /// The files chosen so far, by name.
  final List<String> files;

  /// Called with the index of a file to remove; files have no remove key
  /// when null.
  final ValueChanged<int>? onRemoved;

  /// A label above the plate.
  final String? label;

  /// What it takes, beside the key.
  final String? message;

  /// A note below it.
  final String? helperText;

  /// An error below it, in place of the note.
  final String? errorText;

  /// Whether a dragged file is over the plate: the lamp in its corner, where
  /// an error's jewel stands, lights until the file leaves or is let go. A
  /// plate that is off, or wrong, keeps its corner as it is.
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final enabled = onPressed != null;
    final remove = RawWidgetsLocalizations.of(context).deleteButtonTooltip;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      group: true,
      window: Semantics(
        container: true,
        label: label,
        child: InkPaint(
          painter: _DropPainter(
            m,
            theme.shapes.card,
            errorText != null,
            lit: dragging && enabled,
          ),
          child: StreamlineSeat(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StreamlineButton(
                        onPressed: onPressed,
                        icon: const StreamlineIcon(StreamlineIcons.upload),
                        child: Text(buttonLabel),
                      ),
                      if (message != null)
                        Text(
                          message!,
                          style: theme.textTheme.small.copyWith(
                            color: c.inkSoft,
                          ),
                        ),
                    ],
                  ),
                  for (var i = 0; i < files.length; i++) ...[
                    if (i == 0) const Gap(12) else const StreamlineDivider(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Row(
                        children: [
                          StreamlineIcon(
                            StreamlineIcons.file,
                            size: 18,
                            color: c.inkSoft,
                          ),
                          const Gap(10),
                          Expanded(
                            child: Text(
                              files[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.body.copyWith(
                                color: c.ink,
                              ),
                            ),
                          ),
                          if (onRemoved != null)
                            StreamlineFieldButton(
                              icon: const StreamlineIcon(StreamlineIcons.close),
                              semanticLabel: '$remove ${files[i]}',
                              onPressed: () => onRemoved!(i),
                            ),
                        ],
                      ),
                    ),
                  ],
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
    properties
      ..add(StringProperty('buttonLabel', buttonLabel))
      ..add(IntProperty('files', files.length))
      ..add(FlagProperty('dragging', value: dragging, ifTrue: 'dragging'));
  }
}

class _DropPainter extends CustomPainter {
  _DropPainter(this.m, this.radius, this.error, {this.lit = false});

  final Metal m;
  final double radius;
  final bool error;

  /// A dragged file is over the plate: its lamp lights, the lamp pools in
  /// its face and its rim lights as a focused part's does.
  final bool lit;

  @override
  void paint(Canvas c, Size s) {
    final outer = rr(Offset.zero & s, radius);
    final face = m.seat(c, outer, ground: m.enamel);
    c.rrect(face, Ink(m.enamel));
    if (lit) m.pool(c, face, 0, lamp: 1);
    innerShadowAll(c, face, 3, const Color(0x40000000), dy: 1.6);
    if (lit) m.rimLamp(c, outer, face, 1);
    if (error) {
      m.jewel(
        c,
        Offset(face.right - 16, face.top + 16),
        4.6,
        1,
        color: m.colors.error,
      );
    } else if (lit) {
      m.jewel(
        c,
        Offset(face.right - 16, face.top + 16),
        4.6,
        1,
        color: m.colors.lamp,
      );
    }
  }

  @override
  bool shouldRepaint(_DropPainter old) =>
      old.m != m ||
      old.radius != radius ||
      old.error != error ||
      old.lit != lit;
}
