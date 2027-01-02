import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'arrow_button.dart';
import 'common.dart';
import 'held_mouse.dart';
import 'list_surface.dart';
import 'select_face.dart';

/// How the parts of a date or a time are drawn in a [Win95CalendarField].
class Win95DateParts {
  const Win95DateParts._(this._words, this._ink, this._look, this._end);

  final TextStyle _words;
  final Color _ink;
  final Win95StyleOf _look;

  // How much room the button takes.
  final int _end;

  bool get _enabled => !_look.states.contains(WidgetState.disabled);

  Widget _word(BuildContext context, String text, Color color) =>
      ExcludeSemantics(
        child: win95Label(context, Text(text), style: _words, color: color),
      );

  /// What stands between two segments.
  Widget literal(BuildContext context, String text) =>
      _word(context, text, _ink);

  /// A part that the user can change. A number is as wide as its longest one and
  /// stands at the end.
  Widget segment(BuildContext context, RawDateSegmentDetails part) =>
      _segment(context, part, isPadded: true);

  /// As [segment], and only as wide as its number: a month then begins where the
  /// words of a week do.
  Widget tightSegment(BuildContext context, RawDateSegmentDetails part) =>
      _segment(context, part, isPadded: part.isPlaceholder);

  Widget _segment(
    BuildContext context,
    RawDateSegmentDetails part, {
    required bool isPadded,
  }) {
    final c = Win95Theme.of(context).colors;
    final focused = part.states.contains(WidgetState.focused);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: !isPadded
            ? 0
            : Win95Grid.of(context).size(
                win95WidthOf(context, '0', _words) *
                    (part.type == RawDateSegmentType.year ? 4 : 2),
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
          child: _word(
            context,
            part.text,
            focused
                ? c.onSelection
                : part.isPlaceholder
                ? c.disabledText
                : _ink,
          ),
        ),
      ),
    );
  }

  /// The edge of the field round [child].
  Widget frame(BuildContext context, Set<WidgetState> states, Widget child) {
    final c = Win95Theme.of(context).colors;
    return Win95Paint(
      minSize: _look.pixelMinimumSize(Win95Grid.of(context)) ?? (21, 21),
      painter: (canvas) => canvas
        ..rect(
          0,
          0,
          canvas.width,
          canvas.height,
          _look.backgroundColor ?? (_enabled ? c.field : c.face),
        )
        ..edge(Win95Edge.field, c),
      child: win95Padding(
        context,
        Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: child,
        ),
        start: 4,
        top: 4,
        end: _end + 4,
        bottom: 4,
      ),
    );
  }

  /// Segments without an edge, to stand beside others in one [frame].
  static Widget bare(
    BuildContext context,
    Set<WidgetState> states,
    Widget parts,
  ) => parts;
}

/// A field of dates with a button that opens a calendar. With a finger, or where
/// nothing can be typed, all of it is a button, with its date in words.
class Win95CalendarField extends StatefulWidget {
  /// A field that [builder] draws with a mouse; null where it can't be typed.
  const Win95CalendarField({
    super.key,
    required this.enabled,
    required this.words,
    required this.semanticLabel,
    this.autofocus = false,
    required this.layers,
    this.onOpened,
    this.onEscape,
    required this.listBuilder,
    this.builder,
  });

  /// Whether the user can change it.
  final bool enabled;

  /// Its dates in words, for a field that is a button; null when it has none.
  final String? words;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Whether it has the focus from the start.
  final bool autofocus;

  /// Its styles.
  final List<Win95Style?> layers;

  /// Called when the calendar opens.
  final VoidCallback? onOpened;

  /// Called when Escape closes the calendar.
  final VoidCallback? onEscape;

  /// What opens, and how to close it.
  final Widget Function(BuildContext context, VoidCallback close) listBuilder;

  /// The dates; null where they can't be typed.
  final Widget Function(BuildContext context, Win95DateParts parts)? builder;

  @override
  State<Win95CalendarField> createState() => _Win95CalendarFieldState();
}

class _Win95CalendarFieldState extends State<Win95CalendarField> {
  final FocusNode _parts = FocusNode(
    debugLabel: 'Win95CalendarField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  KeyEventResult _key(KeyEvent event, VoidCallback toggle) {
    final opens =
        event.logicalKey == LogicalKeyboardKey.f4 ||
        event.logicalKey == LogicalKeyboardKey.arrowDown &&
            HardwareKeyboard.instance.isAltPressed;
    if (!widget.enabled || !opens || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    toggle();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final touched = Win95Theme.isTouched(context);
    final grid = Win95Grid.of(context);
    return RawPopover(
      motion: RawMotion.none,
      placement: RawPopoverPlacement(
        // Over the last line of the field.
        gap: -grid.unit,
        margin: touched ? grid.size(8) : 0,
        fit: RawPopoverFit.whole,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      onOpenChanged: (open) {
        if (open) widget.onOpened?.call();
      },
      onOpenChangeRequested: (request) {
        if (!request.open && request.reason == RawOpenChangeReason.escape) {
          widget.onEscape?.call();
        }
        return true;
      },
      anchorBuilder: (context, anchor) => Focus(
        focusNode: _parts,
        includeSemantics: false,
        onKeyEvent: (node, event) => _key(event, anchor.toggle),
        child: switch (widget.builder) {
          final builder? when !touched => _typed(context, anchor, builder),
          _ => _button(context, anchor),
        },
      ),
      overlayBuilder: (context, info) => win95Padding(
        context,
        Win95ListSurface(
          // In a window too low for it.
          child: SingleChildScrollView(
            child: widget.listBuilder(context, info.close),
          ),
        ),
        start: touched ? 0 : 4,
      ),
    );
  }

  Widget _button(BuildContext context, RawOverlayAnchor anchor) =>
      Win95HeldMouse(
        isOpen: anchor.isOpen,
        isList: true,
        toggle: widget.enabled ? ([_]) => anchor.toggle() : null,
        builder: (context, toggle) => RawTapTargetPadding(
          child: RawButton(
            onPressed: toggle,
            autofocus: widget.autofocus,
            expanded: anchor.isOpen,
            semanticLabel: widget.semanticLabel,
            semanticValue: widget.words,
            mouseCursor: win95Cursor(widget.layers),
            builder: (context, states, _) => Win95SelectFace(
              label: widget.words,
              isOpen: anchor.isOpen,
              states: states,
              layers: widget.layers,
            ),
          ),
        ),
      );

  // With a mouse and a keyboard.
  Widget _typed(
    BuildContext context,
    RawOverlayAnchor anchor,
    Widget Function(BuildContext context, Win95DateParts parts) builder,
  ) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final enabled = widget.enabled;
    final states = {if (!enabled) WidgetState.disabled};
    final look = Win95StyleOf(widget.layers, states);
    final words = look.text(theme.textTheme.body);
    final button = win95ArrowWidth(context, words);
    void toggle() {
      // The focus comes back to the field when the calendar closes.
      if (!_parts.hasFocus) {
        _parts.traversalDescendants.firstOrNull?.requestFocus();
      }
      anchor.toggle();
    }

    return Stack(
      children: [
        builder(
          context,
          Win95DateParts._(
            words,
            look.foregroundColor ?? (enabled ? c.fieldText : c.disabledText),
            look,
            button,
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
            enabled: enabled,
            expanded: anchor.isOpen,
            label: RawWidgetsLocalizations.of(context).datePickerHelpText,
            onTap: enabled ? toggle : null,
            excludeSemantics: true,
            child: MouseRegion(
              cursor: win95Cursor(widget.layers).resolve(states),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // A mouse opens it with the press, a finger with a tap.
                onTapDown: !enabled
                    ? null
                    : (press) {
                        if (press.kind == PointerDeviceKind.mouse) toggle();
                      },
                onTapUp: !enabled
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
