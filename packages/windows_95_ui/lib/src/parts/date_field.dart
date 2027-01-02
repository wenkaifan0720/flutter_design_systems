import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'arrow_button.dart';
import 'calendar.dart';
import 'common.dart';
import 'field.dart';
import 'list_surface.dart';
import 'select_face.dart';

/// A field for a date, with a button that opens a calendar.
///
/// With a mouse and a keyboard the day, the month and the year can be typed or
/// changed with the arrow keys, and Alt with the down arrow opens the calendar.
/// With a finger the whole field opens it.
///
/// ```dart
/// Win95DateField(
///   labelText: '&Due:',
///   value: due,
///   onChanged: (date) => setState(() => due = date),
/// )
/// ```
///
/// {@category Forms}
class Win95DateField extends StatefulWidget {
  /// A date field with [value].
  const Win95DateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.currentDate,
    this.selectableDayPredicate,
    this.autofocus = false,
    this.onEditingComplete,
    this.labelText,
    this.semanticLabel,
    this.style,
    this.calendarStyle,
  });

  /// The date; null for none.
  final DateTime? value;

  /// Called with the new date, or with null when a part of it is cleared; null
  /// disables the field.
  final ValueChanged<DateTime?>? onChanged;

  /// The first date that can be chosen; null for the year 1753.
  final DateTime? firstDate;

  /// The last date that can be chosen; null for the year 9999.
  final DateTime? lastDate;

  /// The day with a red ring in the calendar; null for the device's date.
  final DateTime? currentDate;

  /// Whether a day can be chosen in the calendar; null allows all.
  final bool Function(DateTime day)? selectableDayPredicate;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Called when the user presses Enter.
  final VoidCallback? onEditingComplete;

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [Win95ThemeData.selectStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The style of its calendar, over [Win95ThemeData.calendarStyle].
  final Win95Style? calendarStyle;

  @override
  State<Win95DateField> createState() => _Win95DateFieldState();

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

class _Win95DateFieldState extends State<Win95DateField> {
  final MenuController _calendar = MenuController();
  final FocusNode _parts = FocusNode(
    debugLabel: 'Win95DateField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The date as the calendar opened: Escape brings it back.
  DateTime? _before;

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  KeyEventResult _key(FocusNode node, KeyEvent event, VoidCallback toggle) {
    final opens =
        event.logicalKey == LogicalKeyboardKey.f4 ||
        event.logicalKey == LogicalKeyboardKey.arrowDown &&
            HardwareKeyboard.instance.isAltPressed;
    if (!_enabled || !opens || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    toggle();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final touched = Win95Theme.isTouched(context);
    final name =
        widget.semanticLabel ?? Win95AccessWords.plain(widget.labelText);
    return Win95Field(
      labelText: widget.labelText,
      enabled: _enabled,
      child: RawPopover(
        controller: _calendar,
        motion: RawMotion.none,
        placement: RawPopoverPlacement(
          // Over the last line of the field.
          gap: -Win95Grid.of(context).unit,
          margin: touched ? Win95Grid.of(context).size(8) : 0,
          fit: RawPopoverFit.whole,
          matchAnchorWidth: false,
          maxWidth: double.infinity,
        ),
        onOpenChanged: (open) {
          if (open) _before = widget.value;
        },
        onOpenChangeRequested: (request) {
          if (!request.open &&
              request.reason == RawOpenChangeReason.escape &&
              widget.value != _before) {
            widget.onChanged?.call(_before);
          }
          return true;
        },
        anchorBuilder: (context, anchor) => touched
            ? _button(context, anchor, name)
            : Focus(
                focusNode: _parts,
                includeSemantics: false,
                onKeyEvent: (node, event) => _key(node, event, anchor.toggle),
                child: _typed(context, anchor, name),
              ),
        overlayBuilder: (context, info) => win95Padding(
          context,
          Win95ListSurface(
            child: Win95ChoosingMonth(
              selected: widget.value,
              isList: true,
              autofocus: true,
              onMoved: widget.onChanged,
              onPicked: (day) {
                info.close();
                widget.onChanged?.call(day as DateTime);
              },
              firstDate: widget.firstDate,
              lastDate: widget.lastDate,
              currentDate: widget.currentDate,
              selectableDayPredicate: widget.selectableDayPredicate,
              style: widget.calendarStyle,
            ),
          ),
          start: touched ? 0 : 4,
        ),
      ),
    );
  }

  List<Win95Style?> get _layers => [
    widget.style,
    Win95Theme.of(context).selectStyle,
  ];

  // With a finger.
  Widget _button(BuildContext context, RawOverlayAnchor anchor, String? name) {
    final value = widget.value;
    final date = value == null
        ? null
        : RawWidgetsLocalizations.of(context).formatMediumDate(value);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: _enabled ? anchor.toggle : null,
        autofocus: widget.autofocus,
        expanded: anchor.isOpen,
        semanticLabel: name,
        semanticValue: date,
        mouseCursor: win95Cursor(_layers),
        builder: (context, states, _) => Win95SelectFace(
          label: date,
          isOpen: anchor.isOpen,
          states: states,
          layers: _layers,
        ),
      ),
    );
  }

  // With a mouse and a keyboard.
  Widget _typed(BuildContext context, RawOverlayAnchor anchor, String? name) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final states = {if (!_enabled) WidgetState.disabled};
    final look = Win95StyleOf(_layers, states);
    final words = look.text(theme.textTheme.body);
    final ink =
        look.foregroundColor ?? (_enabled ? c.fieldText : c.disabledText);
    final button = win95ArrowWidth(context, words);
    final digit = win95WidthOf(context, '0', words);
    Widget word(String text, Color color) => ExcludeSemantics(
      child: win95Label(context, Text(text), style: words, color: color),
    );
    void toggle() {
      // The focus comes back to the field when the calendar closes.
      if (!_parts.hasFocus) {
        _parts.traversalDescendants.firstOrNull?.requestFocus();
      }
      anchor.toggle();
    }

    return Stack(
      children: [
        RawDateField(
          value: widget.value,
          onChanged: widget.onChanged,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          currentDate: widget.currentDate,
          autofocus: widget.autofocus,
          onEditingComplete: widget.onEditingComplete,
          semanticLabel: name,
          literalBuilder: (context, text) => word(text, ink),
          segmentBuilder: (context, part) {
            final focused = part.states.contains(WidgetState.focused);
            // As wide as its longest number, and the number at the end.
            return ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: grid.size(
                  digit * (part.type == RawDateSegmentType.year ? 4 : 2),
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                widthFactor: 1,
                heightFactor: 1,
                child: Win95Paint(
                  painter: (canvas) {
                    if (!focused) return;
                    canvas.rect(0, 0, canvas.width, canvas.height, c.selection);
                  },
                  child: word(
                    part.text,
                    focused
                        ? c.onSelection
                        : part.isPlaceholder
                        ? c.disabledText
                        : ink,
                  ),
                ),
              ),
            );
          },
          frameBuilder: (context, states, parts) => Win95Paint(
            minSize: look.pixelMinimumSize(grid) ?? (21, 21),
            painter: (canvas) => canvas
              ..rect(
                0,
                0,
                canvas.width,
                canvas.height,
                look.backgroundColor ?? (_enabled ? c.field : c.face),
              )
              ..edge(Win95Edge.field, c),
            child: win95Padding(
              context,
              Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: parts,
              ),
              start: 4,
              top: 4,
              end: button + 4,
              bottom: 4,
            ),
          ),
        ),
        PositionedDirectional(
          top: grid.size(2),
          bottom: grid.size(2),
          end: grid.size(2),
          width: grid.size(button),
          child: Semantics(
            container: true,
            button: true,
            enabled: _enabled,
            expanded: anchor.isOpen,
            label: RawWidgetsLocalizations.of(context).datePickerHelpText,
            onTap: _enabled ? toggle : null,
            excludeSemantics: true,
            child: MouseRegion(
              cursor: win95Cursor(_layers).resolve(states),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // A mouse opens it with the press, a finger with a tap.
                onTapDown: !_enabled
                    ? null
                    : (press) {
                        if (press.kind == PointerDeviceKind.mouse) toggle();
                      },
                onTapUp: !_enabled
                    ? null
                    : (tap) {
                        if (tap.kind != PointerDeviceKind.mouse) toggle();
                      },
                child: Win95ArrowFace(
                  arrow: win95ArrowFor(context),
                  times: win95TimesOf(context, words),
                  states: states,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
