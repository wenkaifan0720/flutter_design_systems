import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrows.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// A field for a date with two little arrows beside it.
///
/// The day, the month and the year are parts of their own: click one and type it,
/// or change it with the little arrows or the arrow keys.
///
/// ```dart
/// MacOs9DateField(
///   labelText: 'Due:',
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
///
/// {@category Forms}
class MacOs9DateField extends StatefulWidget {
  /// A date field with [value].
  const MacOs9DateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.semanticLabel,
    this.style,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the new date, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen; null for the year 1.
  final DateTime? firstDate;

  /// The last date that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day that the arrows begin with when there is no [value]; null for the
  /// device's date.
  final DateTime? currentDate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Return.
  final VoidCallback? onEditingComplete;

  /// The label before it.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize` and
  /// `textStyle`.
  final MacOs9Style? style;

  @override
  State<MacOs9DateField> createState() => _MacOs9DateFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _MacOs9DateFieldState extends State<MacOs9DateField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'MacOs9DateField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The part that the arrows change: the last one that had the focus.
  RawDateSegmentType _part = RawDateSegmentType.day;

  // The parts in the order of the language.
  final List<RawDateSegmentType> _order = [];

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  void _step(int by) {
    if (!_parts.hasFocus && !MacOs9Theme.isTouched(context)) {
      _parts.traversalDescendants.firstOrNull?.requestFocus();
      _part = _order.firstOrNull ?? _part;
    }
    final value = widget.value;
    final now = widget.currentDate ?? DateTime.now();
    var next = DateTime(now.year, now.month, now.day);
    if (value != null) {
      var DateTime(:year, :month, :day) = value;
      switch (_part) {
        case RawDateSegmentType.year:
          year += by;
        case RawDateSegmentType.month:
          month += by;
          if (month < 1 || month > 12) {
            year += by;
            month -= 12 * by;
          }
        case _:
          next = DateTime(year, month, day + by);
          return _choose(next);
      }
      // The 31st of a shorter month is its last day.
      final last = DateTime(year, month + 1, 0).day;
      next = DateTime(year, month, day > last ? last : day);
    }
    _choose(next);
  }

  void _choose(DateTime date) {
    final MacOs9DateField(:firstDate, :lastDate) = widget;
    if (firstDate != null && date.isBefore(firstDate) ||
        lastDate != null && date.isAfter(lastDate) ||
        date.year < 1 ||
        date.year > 9999) {
      return;
    }
    widget.onChanged?.call(date);
  }

  @override
  Widget build(BuildContext context) {
    _order.clear();
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final enabled = widget.onChanged != null;
    final touched = MacOs9Theme.isTouched(context);
    final layers = [widget.style, theme.textFieldStyle];
    final states = {if (!enabled) WidgetState.disabled};
    final look = MacOs9StyleOf(layers, states);
    final words = look.text(theme.textTheme.body);
    final ink = look.foregroundColor ?? c.fieldText;
    final (above, below) = macOs9RoomAbout(
      context,
      macOs9LineOf(context, words),
      4,
      4,
    );
    Widget word(String text, Color color) => ExcludeSemantics(
      child: macOs9Label(Text(text), style: words, color: color),
    );
    RawDateField field() => RawDateField(
      value: widget.value,
      onChanged: widget.onChanged,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      autofocus: widget.autofocus,
      onEditingComplete: widget.onEditingComplete,
      semanticLabel: widget.semanticLabel ?? widget.labelText,
      literalBuilder: (context, text) => word(text, ink),
      segmentBuilder: (context, part) {
        final focused = part.states.contains(WidgetState.focused);
        if (focused) _part = part.type;
        if (!_order.contains(part.type)) _order.add(part.type);
        return MacOs9Paint(
          painter: (canvas) {
            if (!focused) return;
            canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
          },
          child: word(part.text, part.isPlaceholder ? c.disabledText : ink),
        );
      },
      frameBuilder: (context, _, parts) => MacOs9Paint(
        minSize:
            look.pixelMinimumSize(grid) ?? (24, MacOs9FieldWithArrows.height),
        painter: (canvas) => macOs9FieldFace(
          canvas,
          0,
          0,
          canvas.width,
          canvas.height,
          c,
          states: macOs9Shown(context, {
            ...states,
            if (_parts.hasFocus) WidgetState.focused,
          }),
          color: look.backgroundColor ?? c.field,
          rings: false,
        ),
        child: macOs9Padding(
          context,
          Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: parts,
          ),
          start: touched ? 10 : 3,
          top: above,
          end: touched ? 10 : 3,
          bottom: below,
        ),
      ),
    );
    return MacOs9Field(
      labelText: widget.labelText,
      enabled: enabled,
      focusNode: _parts,
      child: ListenableBuilder(
        listenable: _parts,
        builder: (context, _) {
          // The arrows belong to the date that the user works on.
          final lit = touched || _parts.hasFocus;
          return MacOs9Arrows(
            field: Focus(
              focusNode: _parts,
              includeSemantics: false,
              child: field(),
            ),
            focusNode: _parts,
            decrement: _Arrow(
              isUp: false,
              isLit: lit,
              onStep: enabled ? () => _step(-1) : null,
            ),
            increment: _Arrow(
              isUp: true,
              isLit: lit,
              onStep: enabled ? () => _step(1) : null,
            ),
          );
        },
      ),
    );
  }
}

// One of the little arrows, which goes on while it is held. A screen reader
// changes the parts of the field instead.
class _Arrow extends StatefulWidget {
  const _Arrow({required this.isUp, required this.isLit, required this.onStep});

  final bool isUp, isLit;
  final VoidCallback? onStep;

  @override
  State<_Arrow> createState() => _ArrowState();
}

class _ArrowState extends State<_Arrow> {
  Timer? _timer;
  bool _isHeld = false;

  void _down(PointerDownEvent event) {
    if (widget.onStep == null) return;
    setState(() => _isHeld = true);
    widget.onStep!();
    _timer = Timer(const Duration(milliseconds: 250), () {
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        widget.onStep?.call();
      });
    });
  }

  void _up(PointerEvent event) {
    _timer?.cancel();
    if (_isHeld) setState(() => _isHeld = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: MacOs9ArrowFace(
        isUp: widget.isUp,
        states: {
          if (widget.onStep == null || !widget.isLit) WidgetState.disabled,
          if (_isHeld) WidgetState.pressed,
        },
      ),
    ),
  );
}
