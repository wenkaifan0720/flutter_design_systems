// Only for this package, so its small members go without a comment.
// ignore_for_file: public_member_api_docs

import 'package:flutter/rendering.dart' show OverflowBoxFit;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field_button.dart';
import 'held_mouse.dart';
import 'pane.dart';
import 'select.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// How the parts of a date or a time look in a field.
class MacOs9DateParts {
  const MacOs9DateParts(this.layers, {required this.enabled, this.onPart});

  final List<MacOs9Style?> layers;
  final bool enabled;

  /// Called with the kind of each part as it is built.
  final void Function(RawDateSegmentDetails part)? onPart;

  MacOs9StyleOf get _look =>
      MacOs9StyleOf(layers, {if (!enabled) WidgetState.disabled});

  Widget word(BuildContext context, String text, {bool isPale = false}) {
    final theme = MacOs9Theme.of(context);
    return ExcludeSemantics(
      child: macOs9Label(
        Text(text),
        style: _look.text(theme.textTheme.body),
        color: isPale || !enabled
            ? theme.colors.disabledText
            : _look.foregroundColor ?? theme.colors.fieldText,
      ),
    );
  }

  Widget literal(BuildContext context, String text) => word(context, text);

  Widget segment(BuildContext context, RawDateSegmentDetails part) {
    onPart?.call(part);
    final focused = part.states.contains(WidgetState.focused);
    final selection = MacOs9Theme.of(context).colors.selection;
    return MacOs9Paint(
      painter: (canvas) {
        if (!focused) return;
        canvas.rect(0, 0, canvas.width, canvas.height, selection);
      },
      child: word(context, part.text, isPale: part.isPlaceholder),
    );
  }

  /// The day, the month and the year without a frame of their own.
  static Widget bare(
    BuildContext context,
    Set<WidgetState> states,
    Widget parts,
  ) => parts;

  /// The white box round [child], with room for [end] pixels after it.
  Widget frame(
    BuildContext context,
    Widget child, {
    bool focused = false,
    bool isError = false,
    bool rings = false,
    int? height,
    int? start,
    int? end,
  }) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = _look;
    final line = macOs9LineOf(context, look.text(theme.textTheme.body));
    final (above, below) = macOs9RoomAbout(context, line, 4, 4);
    final side = touched ? 10 : 3;
    return MacOs9Paint(
      minSize: look.pixelMinimumSize(grid) ?? (24, height ?? 24),
      painter: (canvas) => macOs9FieldFace(
        canvas,
        0,
        0,
        canvas.width,
        canvas.height,
        theme.colors,
        states: macOs9Shown(context, {
          if (!enabled) WidgetState.disabled,
          if (isError) WidgetState.error,
          if (focused) WidgetState.focused,
        }),
        color: look.backgroundColor ?? theme.colors.field,
        rings: rings,
      ),
      child: macOs9Padding(
        context,
        Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: child,
        ),
        start: start ?? side,
        top: above,
        end: end ?? side,
        bottom: below,
      ),
    );
  }
}

final MacOs9Picture _calendar = MacOs9Picture(const [
  '..I...I..',
  'IIIIIIIII',
  'I.......I',
  'I.I.I.I.I',
  'I.......I',
  'I.I.I.I.I',
  'I.......I',
  'IIIIIIIII',
]);

/// A field of dates with a button that opens a calendar. Where nothing can be
/// typed all of it is a button.
class MacOs9CalendarField extends StatefulWidget {
  const MacOs9CalendarField({
    super.key,
    required this.parts,
    required this.isError,
    required this.calendar,
    required Widget this.child,
  }) : words = null,
       semanticLabel = null,
       styles = const [];

  /// A button that says [words].
  const MacOs9CalendarField.button({
    super.key,
    required this.parts,
    required this.isError,
    required this.calendar,
    required this.words,
    required this.semanticLabel,
    required this.styles,
  }) : child = null;

  /// What is chosen; null for nothing.
  final String? words;
  final String? semanticLabel;
  final List<MacOs9Style?> styles;

  final MacOs9DateParts parts;
  final bool isError;

  /// Builds the calendar, which calls the function to close itself.
  final Widget Function(BuildContext context, VoidCallback close) calendar;

  /// What is typed into.
  final Widget? child;

  @override
  State<MacOs9CalendarField> createState() => _MacOs9CalendarFieldState();
}

class _MacOs9CalendarFieldState extends State<MacOs9CalendarField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'MacOs9CalendarField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final name = RawWidgetsLocalizations.of(context).datePickerHelpText;
    final enabled = widget.parts.enabled;
    final field = switch (widget.child) {
      null => null,
      final child => Focus(
        focusNode: _parts,
        includeSemantics: false,
        child: child,
      ),
    };
    return RawPopover(
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      semanticLabel: name,
      placement: RawPopoverPlacement(
        gap: grid.size(2),
        matchAnchorWidth: false,
        maxWidth: double.infinity,
        fit: RawPopoverFit.whole,
      ),
      overlayBuilder: (context, info) => ConstrainedBox(
        constraints: BoxConstraints(
          // With a finger it ends where the field does, if a week has room.
          maxWidth: touched && info.anchorRect.width >= grid.size(286)
              ? math.min(info.maxSize.width, info.anchorRect.width)
              : info.maxSize.width,
          maxHeight: info.maxSize.height,
        ),
        child: MacOs9Paint(
          painter: (canvas) =>
              MacOs9Pane.shadow(canvas, theme.colors.shades[2]),
          child: SingleChildScrollView(
            child: widget.calendar(context, info.close),
          ),
        ),
      ),
      anchorBuilder: (context, anchor) => field == null
          ? _button(context, anchor)
          : ListenableBuilder(
              listenable: _parts,
              builder: (context, _) => widget.parts.frame(
                context,
                focused: _parts.hasFocus || anchor.isOpen,
                isError: widget.isError,
                rings: true,
                // As in a text field.
                start: touched ? 10 : 5,
                end: touched ? 10 : 5,
                MacOs9Row(
                  children: [
                    Expanded(child: field),
                    SizedBox(
                      height: grid.size(
                        macOs9LineOf(context, theme.textTheme.body),
                      ),
                      child: OverflowBox(
                        minHeight: 0,
                        maxHeight: double.infinity,
                        fit: OverflowBoxFit.deferToChild,
                        child: MacOs9FieldButton(
                          picture: _calendar,
                          semanticLabel: name,
                          isSelected: anchor.isOpen,
                          onPressed: enabled ? anchor.toggle : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _button(BuildContext context, RawOverlayAnchor anchor) {
    final words = switch (widget.words) {
      null => null,
      final words => MacOs9SelectItem<Object>(value: words, label: words),
    };
    return MacOs9HeldMouse(
      isOpen: anchor.isOpen,
      toggle: widget.parts.enabled ? anchor.toggle : null,
      builder: (context, toggle) => RawTapTargetPadding(
        child: RawButton(
          onPressed: toggle,
          expanded: anchor.isOpen,
          semanticLabel: widget.semanticLabel,
          semanticValue: widget.words,
          mouseCursor: macOs9Cursor(widget.styles),
          builder: (context, states, _) => MacOs9PopUpFace(
            items: [?words],
            chosen: words,
            isOpen: anchor.isOpen,
            states: states,
            layers: widget.styles,
          ),
        ),
      ),
    );
  }
}
