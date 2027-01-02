import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart';
import 'field.dart';
import 'field_rows.dart';
import 'lists.dart';
import 'menus.dart';
import 'rim_scroll.dart';

/// The two values of a [StreamlineRangeSlider].
///
/// {@category Inputs}
typedef StreamlineRangeValues = RawRangeValues;

/// A slider with two knobs, for a range. Each knob takes the focus, and the
/// arrow keys move it. A knob can't pass the other one or come closer to it
/// than [minGap].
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
  /// A range slider with [values].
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
    this.style,
  });

  /// The start and the end of the range.
  final StreamlineRangeValues values;

  /// Called when a knob moves; null disables the slider.
  final ValueChanged<StreamlineRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps the knobs snap to; null has none.
  final int? divisions;

  /// The least distance between the two values.
  final double minGap;

  /// Called when a knob is taken.
  final ValueChanged<StreamlineRangeValues>? onChangeStart;

  /// Called when a knob is let go.
  final ValueChanged<StreamlineRangeValues>? onChangeEnd;

  /// The name of the start knob for a screen reader.
  final String? startLabel;

  /// The name of the end knob for a screen reader.
  final String? endLabel;

  /// Writes a value for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  static const double _knob = 13.5;
  static const double _height = 36;
  static const double _thumb = 2 * _knob + 3;

  /// Its style, over [StreamlineThemeData.rangeSliderStyle]. Uses
  /// `backgroundColor` for the range, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).rangeSliderStyle,
  ], _build);

  Widget _build(BuildContext context) => SizedBox(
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
              child: StreamlinePaint(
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

// How high a tag is at the text's own size.
const double _tagHeight = 32;

// The window's room above and below a tag field's tags and line, with which a
// field with a tag is as high as a text field: 7, or 5 on a computer.
double _tagRoomOf(StreamlineThemeData theme) =>
    ((theme.density.height(fieldHeight, least: 24) - _tagHeight) / 2).clamp(
      0,
      7,
    );

/// A field that turns text into tags, each with a cross that removes it. The
/// [options] that match the text show in a list below it. Enter or one of the
/// [separators] makes a tag, and Backspace in an empty field removes the last
/// one.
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
  /// A field with the tags [values].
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
    this.style,
  });

  static String _words(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// The options it suggests.
  final Iterable<T> options;

  /// The text of a tag.
  final String Function(T value) displayStringForOption;

  /// Makes a tag from typed text; null allows only [options].
  final T? Function(String text)? onCreate;

  /// The most tags; null sets no limit.
  final int? maxTags;

  /// The characters that make a tag, besides Enter.
  final List<String> separators;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Shown while it has no tags.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [StreamlineThemeData.tagInputStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).tagInputStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    // The line's node, for a press on the window round the tags.
    FocusNode? line;
    final error = errorText != null;
    final room = _tagRoomOf(StreamlineTheme.of(context));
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
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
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
                  air: fieldAir - room,
                ),
              ),
            );
          },
          tagBuilder: (context, value, tag) {
            final drawn = _Tag(
              label: displayStringForOption(value),
              focused: tag.focused,
              enabled: enabled,
              onDeleted: tag.onDeleted,
            );
            return enabled ? tag.withRemoveTarget(drawn) : drawn;
          },
          optionBuilder: (context, option, states) => StreamlineMenuItem(
            label: displayStringForOption(option),
            states: states,
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered),
          ),
          motion: fieldListMotion(context),
          surfaceBuilder: (context, list) => Padding(
            // On both sides: the list may open upwards.
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AppContent(
              child: StreamlineMenuSurface(
                animation: RawCombobox.animationOf(context),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: RimScroll(
                    clip: false,
                    rowExtent: menuRowHeightOf(context),
                    child: StreamlineFieldRows(child: list),
                  ),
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
                room,
                error ? Metal.windowJewelRoom + 6 : 12,
                room,
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...tags,
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      // The hint of an empty field has the whole line.
                      minWidth: tags.isEmpty ? double.infinity : 96,
                    ),
                    child: IntrinsicWidth(
                      child: Padding(
                        // Without tags the text starts where a text field's
                        // does.
                        padding: EdgeInsetsDirectional.only(
                          start: tags.isEmpty ? 6 : 4,
                        ),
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

/// A tag in the field, with its cross.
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
    final h = math.max(_tagHeight, scaler.scale(13.5) + 16);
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
            m.end(Offset.zero & s),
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
                      paint: (cv, s, v) =>
                          m.streak(cv, m.end(Offset.zero & s), v, gloss: true),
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

/// A place to add files: a button that opens the platform's file picker, which
/// the app does in [onPressed], and a list of the chosen files, each with a
/// button that removes it. An app that takes dropped files sets [dragging]
/// while one is over it.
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
  /// A place to add files.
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
    this.style,
  });

  /// Called when the button is pressed, to open a file picker; null disables
  /// it.
  final VoidCallback? onPressed;

  /// The label of the button.
  final String buttonLabel;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file to remove; null shows no buttons for it.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? label;

  /// A text beside the button, as which files it takes.
  final String? message;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether a dragged file is over it, which lights a lamp in its corner. It
  /// has no effect while it is disabled or shows an error.
  final bool dragging;

  /// Its style, over [StreamlineThemeData.fileUploadStyle]. Uses
  /// `backgroundColor` for the surface, `foregroundColor`, `textStyle`,
  /// `borderRadius` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).fileUploadStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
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
        child: StreamlinePaint(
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
                      AppContent.lit(
                        child: StreamlineButton(
                          onPressed: onPressed,
                          icon: const StreamlineIcon(StreamlineIcons.upload),
                          child: Text(buttonLabel),
                        ),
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
                            AppContent.lit(
                              child: StreamlineFieldButton(
                                icon: const StreamlineIcon(
                                  StreamlineIcons.close,
                                ),
                                semanticLabel: '$remove ${files[i]}',
                                onPressed: () => onRemoved!(i),
                              ),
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

  /// Whether a dragged file is over it: the lamp in its corner goes on, and its
  /// surface and edge light up.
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
