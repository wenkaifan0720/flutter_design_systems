# Recipes

Eight controls most designs need, each built from ui_core's parts with a face of your own. Each recipe names its parts and
says which of them paints, which takes taps, which sets the mouse cursor and which carries what a screen reader hears.
Copy one into your design's folder and repaint it: the colours here are placeholders for your theme's (see "Your first
screen" in the README for a theme of your own).

Every snippet compiles under the package's tests as written. For an AI coding agent building a whole design this way,
the [ui_core_design_system skill](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/skills/ui_core_design_system)
holds the same recipes and the review that goes with them.

## Text field

A label over a framed one-line entry, with help or an error under it, validated by a `RawForm` round the form.

Parts: `RawFormField` (the value, its validation, focus on a failed submit), `RawInputDecorator` (the label, the control, help and error, laid out by your builder), `RawCapCenter` and `RawTextEntryBox` (the line where the box puts it, capitals on the box's middle), and Flutter's `EditableText`.

| | Part |
| --- | --- |
| Paints | The decorator's builder: the frame, its focus and error colours, and where the label, help and error go. The label, help and error widgets come from the decorator (style them with a `DefaultTextStyle`). |
| Takes taps | `EditableText`, from anywhere in the `RawTextEntryBox`; a tap on the label focuses the entry (the decorator). |
| Sets the cursor | `EditableText`: the text cursor. The decorator shows the text cursor over the label too, as Material's text field does. |
| Carries semantics | `EditableText`'s text field node, which the decorator names with the label and gives the error and help as its hint; the error is announced as it appears. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesTextField extends StatefulWidget {
  const NotesTextField({
    super.key,
    required this.label,
    required this.controller,
    this.helper,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;
  final FormFieldValidator<String>? validator;

  @override
  State<NotesTextField> createState() => _NotesTextFieldState();
}

class _NotesTextFieldState extends State<NotesTextField> {
  // One node for the field: the entry takes it, the label's tap and a
  // failed submit move focus to it.
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: widget.controller.text,
      validator: widget.validator,
      builder: (field) => RawInputDecorator(
        labelText: widget.label,
        helperText: widget.helper,
        errorText: field.errorText,
        focusNode: _focus,
        builder: (context, parts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            ?parts.label,
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: parts.isError
                      ? const Color(0xFFB91C1C)
                      : parts.focused
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF94A3B8),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: parts.control,
              ),
            ),
            ?(parts.error ?? parts.helper),
          ],
        ),
        child: RawCapCenter(
          // The typeface's cap height over its em: SF Pro's. The table on
          // RawCapCenter.capHeightFactor has the common faces.
          capHeightFactor: 0.705,
          child: RawTextEntryBox(
            minHeight: 40,
            controller: widget.controller,
            child: EditableText(
              controller: widget.controller,
              focusNode: _focus,
              style: const TextStyle(fontSize: 16, color: Color(0xFF0F172A)),
              cursorColor: const Color(0xFF2563EB),
              backgroundCursorColor: const Color(0xFF94A3B8),
              onChanged: field.didChange,
            ),
          ),
        ),
      ),
    );
  }
}
```

## Date field

The day typed into segments, or picked from a month in a popover beside them.

Parts: `RawInputDecorator`, `RawControlBox` (the field's own height), `RawDateField` (the segments in the locale's order), `RawPopover` with a `RawButton` that opens it, and `RawCalendarDatePicker` on a `RawCalendarController` (the month).

| | Part |
| --- | --- |
| Paints | `segmentBuilder` and `literalBuilder` (each segment, placeholder and separator), your popover surface, and `dayBuilder` (each day: chosen, today, out of range; `day.label` writes its number in the app's digits). |
| Takes taps | Each segment (`RawDateField`; a tap between them goes to the first empty one), the opener's `RawButton`, each day of the month (the calendar). |
| Sets the cursor | `RawDateField`: the text cursor while it takes input. The opener and the days: the click cursor. |
| Carries semantics | `RawDateField`: the field named `semanticLabel` with its value, each segment a node of its own that a screen reader steps up and down. The opener is a button; the popover is a dialog (`role`); each day is a button a screen reader names by its whole date (`dayLabel`). |

```dart
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesDateField extends StatelessWidget {
  const NotesDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.helper,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawInputDecorator(
      labelText: label,
      helperText: helper,
      enabled: onChanged != null,
      builder: (context, parts) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [?parts.label, parts.control, ?(parts.error ?? parts.helper)],
      ),
      // The field's own height, which a pointer's 24 px floor would not give.
      child: RawControlBox(
        minHeight: 40,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          children: [
            Expanded(
              child: RawDateField(
                value: value,
                onChanged: onChanged,
                firstDate: firstDate,
                lastDate: lastDate,
                semanticLabel: label,
                literalBuilder: (context, text) =>
                    ExcludeSemantics(child: Text(text)),
                segmentBuilder: (context, segment) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: segment.states.contains(WidgetState.focused)
                        ? const Color(0xFFDBEAFE)
                        : null,
                  ),
                  child: Text(
                    segment.text,
                    style: TextStyle(
                      color: segment.isPlaceholder
                          ? const Color(0xFF64748B)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
              ),
            ),
            RawPopover(
              semanticLabel: words.datePickerHelpText,
              role: SemanticsRole.dialog,
              anchorBuilder: (context, anchor) => RawTapTargetPadding(
                child: RawButton(
                  semanticLabel: words.datePickerHelpText,
                  onPressed: onChanged == null ? null : anchor.toggle,
                  builder: (context, states, child) =>
                      const SizedBox.square(dimension: 24, child: Text('▾')),
                ),
              ),
              overlayBuilder: (context, info) => NotesMonth(
                initial: value,
                firstDate: firstDate,
                lastDate: lastDate,
                onPicked: (day) {
                  onChanged?.call(day);
                  info.close();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The month the popover shows: the calendar's controller holds the days,
/// the dayBuilder paints each.
class NotesMonth extends StatefulWidget {
  const NotesMonth({
    super.key,
    required this.initial,
    required this.firstDate,
    required this.lastDate,
    required this.onPicked,
  });

  final DateTime? initial;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onPicked;

  @override
  State<NotesMonth> createState() => _NotesMonthState();
}

class _NotesMonthState extends State<NotesMonth> {
  late final RawCalendarController _controller = RawCalendarController(
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
    // Null opens on no day struck: today is drawn as today, not as chosen.
    selectedDate: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: SizedBox(
        width: 300,
        child: RawCalendarDatePicker(
          controller: _controller,
          onChanged: widget.onPicked,
          dayBuilder: (context, day, states) => Center(
            child: Text(
              day.label,
              style: TextStyle(
                color: states.contains(WidgetState.selected)
                    ? const Color(0xFF2563EB)
                    : const Color(0xFF0F172A),
                fontWeight: day.isToday ? FontWeight.w700 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

An empty field opens the month on no day chosen (`selectedDate: null`): today is drawn as today, never as the chosen day.

## Switch row

A settings row whose whole width is the switch, as Material's `SwitchListTile` is.

Parts: one `RawButton` round the row with `toggled`, a `RawControlBox` for the row's height, and a track that only paints.

| | Part |
| --- | --- |
| Paints | The button's builder: the row's hover and focus, and the track and its thumb for on, off and disabled. |
| Takes taps | The `RawButton`: anywhere on the row; Space and Enter flip it from the keyboard. |
| Sets the cursor | The `RawButton`: the click cursor; while it is off it defers to what is under it. |
| Carries semantics | The `RawButton`: one node, a switch with its on or off state (`toggled` drops the button role), named by the row's words. |
| Moves | The track: a 150 ms slide, at once when the app turns motion off (`RawMotionScope`). |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesSwitchRow extends StatelessWidget {
  const NotesSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      // A switch, not a button: a screen reader hears "Sync, switch, on".
      toggled: value,
      builder: (context, states, child) {
        final disabled = states.contains(WidgetState.disabled);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: states.contains(WidgetState.hovered)
                ? const Color(0x0A0F172A)
                : null,
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF2563EB), width: 2)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RawControlBox(
              minHeight: 48,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: disabled
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  _Track(on: value, disabled: disabled),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The switch's face: paint only, the row takes the taps.
class _Track extends StatelessWidget {
  const _Track({required this.on, required this.disabled});

  final bool on;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    // The app's motion setting (RawMotionScope) and the reader's: off lands
    // at once, reduced keeps the short slide.
    final off = RawMotionScope.of(context) == RawMotionMode.off;
    return AnimatedContainer(
      duration: off ? Duration.zero : const Duration(milliseconds: 150),
      width: 40,
      height: 24,
      padding: const EdgeInsets.all(2),
      alignment: on
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: disabled
            ? const Color(0xFFE2E8F0)
            : on
            ? const Color(0xFF2563EB)
            : const Color(0xFF94A3B8),
      ),
      child: const SizedBox.square(
        dimension: 20,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFFFFFF),
          ),
        ),
      ),
    );
  }
}
```

## Slider

A value from 0 to 1 along a track.

Parts: a `GestureDetector` over the track (taps and drags become values), a `RawValueHandle` on it (keys, focus, what a screen reader hears), and the track and thumb, which only paint.

| | Part |
| --- | --- |
| Paints | The track (your widgets) and the handle's builder (the thumb for focused, hovered, dragged and disabled). |
| Takes taps | The track's `GestureDetector`, which tells the handle it is `dragging`; a press on the track or the handle focuses the handle without showing focus. |
| Sets the cursor | One cursor from the slider's state, as Material's `Slider` resolves one: the `MouseRegion` over the track shows click, and grabbing while a drag goes on, so the cursor holds whatever part the pointer crosses; the handle shows grab, grabbing while dragged, the basic arrow when disabled. |
| Carries semantics | The handle: a slider with its value as a percentage (or `semanticFormatterCallback`'s words), and the values Increase and Decrease reach. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesSlider extends StatefulWidget {
  const NotesSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  State<NotesSlider> createState() => _NotesSliderState();
}

class _NotesSliderState extends State<NotesSlider> {
  static const _thumb = 20.0;
  static const _target = 40.0;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final change = widget.onChanged;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final run = width - _thumb;
        double valueAt(Offset local) {
          final dx = rtl ? width - local.dx : local.dx;
          return ((dx - _thumb / 2) / run).clamp(0.0, 1.0);
        }

        void drag(Offset local) => change?.call(valueAt(local));
        final start = widget.value * run + _thumb / 2 - _target / 2;
        // The track takes taps and drags. One cursor from the slider's
        // state, as Material's Slider resolves one, dragging first: the
        // click cursor over the track, and grabbing for the whole drag,
        // whatever part the pointer crosses (RawRangeSlider's rule). The
        // handle grabs, and is grabbing while dragged.
        return MouseRegion(
          cursor: change == null
              ? MouseCursor.defer
              : _dragging
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: change == null ? null : (d) => drag(d.localPosition),
            onHorizontalDragStart: change == null
                ? null
                : (d) {
                    setState(() => _dragging = true);
                    drag(d.localPosition);
                  },
            onHorizontalDragUpdate: change == null
                ? null
                : (d) => drag(d.localPosition),
            onHorizontalDragEnd: (_) => setState(() => _dragging = false),
            onHorizontalDragCancel: () => setState(() => _dragging = false),
            child: SizedBox(
              height: _target,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: _thumb / 2),
                    color: const Color(0xFFCBD5E1),
                  ),
                  PositionedDirectional(
                    start: start,
                    child: RawValueHandle(
                      value: widget.value,
                      onChanged: change,
                      dragging: _dragging,
                      semanticLabel: widget.label,
                      builder: (context, states) => Container(
                        width: _thumb,
                        height: _thumb,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: states.contains(WidgetState.disabled)
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF2563EB),
                          border: states.contains(WidgetState.focused)
                              ? Border.all(
                                  color: const Color(0xFF0F172A),
                                  width: 2,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Segmented choice

One choice of three in even segments across the row. With `multiSelectionEnabled` it is a toolbar's set of toggles instead.

Parts: `RawSegmentedButton` (one tab stop for the group, the arrows between its items, each item a pressable), its `layoutBuilder` (here a `Row` of `Expanded`, for even shares) and its `itemBuilder` (each face).

| | Part |
| --- | --- |
| Paints | `itemBuilder` for each item's states (selected, focused, hovered, pressed, disabled), and your frame round the group. |
| Takes taps | Each item, at least `minimumSize` (40 by 40) whatever its face. |
| Sets the cursor | Each item: the click cursor. |
| Carries semantics | The group, a radio group named `semanticLabel`; each item a radio named by its face's words or `labelOf`. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesViewChoice extends StatelessWidget {
  const NotesViewChoice({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: RawSegmentedButton<String>(
        options: const ['Day', 'Week', 'Month'],
        selected: {value},
        onSelectionChanged: (next) => onChanged(next.single),
        semanticLabel: 'View',
        // Each Expanded gives its item a tight, even share of the row.
        layoutBuilder: (context, items) =>
            Row(children: [for (final item in items) Expanded(child: item)]),
        itemBuilder: (context, option, states) {
          final selected = states.contains(WidgetState.selected);
          return Container(
            width: double.infinity,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF2563EB) : null,
              border: states.contains(WidgetState.focused)
                  ? Border.all(color: const Color(0xFF0F172A), width: 2)
                  : null,
            ),
            child: Text(
              option,
              style: TextStyle(
                color: selected
                    ? const Color(0xFFFFFFFF)
                    : const Color(0xFF0F172A),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

Each item gets the constraints its layout gives it, and its face is given loose constraints up to the item's size, centred: a face drawn edge to edge sizes itself to what it is offered (`width: double.infinity`). `RawSegmentedButton.layoutBuilder`'s doc has the details.

## List row

A row that opens something: one press for the whole row, its title and subtitle read as one.

Parts: a `RawButton` round the row and a `RawControlBox` for its height (48, or 64 with a subtitle).

| | Part |
| --- | --- |
| Paints | The button's builder: the row's hover, press and focus, and its leading part, title, subtitle and chevron. |
| Takes taps | The `RawButton`: anywhere on the row. |
| Sets the cursor | The `RawButton`: the click cursor. |
| Carries semantics | The `RawButton`: one button node that merges the title and subtitle; the chevron is left out (`ExcludeSemantics`). |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesListRow extends StatelessWidget {
  const NotesListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return RawButton(
      onPressed: onTap,
      builder: (context, states, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? const Color(0x140F172A)
              : states.contains(WidgetState.hovered)
              ? const Color(0x0A0F172A)
              : null,
          border: states.contains(WidgetState.focused)
              ? Border.all(color: const Color(0xFF2563EB), width: 2)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RawControlBox(
            minHeight: subtitle == null ? 48 : 64,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              spacing: 16,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16)),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                ),
                // A chevron the screen reader need not hear.
                const ExcludeSemantics(child: Text('›')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

A row with a control of its own at the end (a share button, a switch) gives `RawButton` `mergeSemantics: false`: the row's words still name it, and the control keeps a node a screen reader reaches apart.

## Dialog

An alert that asks before discarding, answered by its actions.

Parts: `RawModalDialogRoute` (the barrier, focus kept inside, Escape and back to close, the route's name and role) and `RawAlertDialog` (title and content that scroll over actions that stay, side by side or stacked when they do not fit, focus on the safe action as it opens).

| | Part |
| --- | --- |
| Paints | `frameBuilder` (the surface), `titleBuilder`, `actionBuilder` (each action's face, for its states), the content you give, and the route's `barrierColor`; the route's builder moves it in from `details.animation`. |
| Takes taps | Each action, which the dialog presses. The barrier closes the route only when `barrierDismissible` (by default not for an alert). |
| Sets the cursor | Each action: the click cursor. |
| Carries semantics | The route: an alert dialog (`isAlert`) named by its title, which is a header; each action a button named by its label. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Future<bool?> confirmDiscard(BuildContext context) {
  return Navigator.of(context).push<bool>(
    RawModalDialogRoute<bool>(
      isAlert: true,
      builder: (context, details) => ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(details.animation),
        child: RawAlertDialog(
          title: 'Discard changes?',
          content: const Text('Your edits to this note will be lost.'),
          actions: [
            RawDialogAction(
              label: 'Keep editing',
              onPressed: () => Navigator.of(context).pop(false),
            ),
            RawDialogAction(
              label: 'Discard',
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
          titleBuilder: (context, title) => Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          // The dialog presses each action; this paints its face.
          actionBuilder: (context, action, details) => Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: action.isDestructiveAction
                  ? const Color(0xFFB91C1C)
                  : const Color(0xFFE2E8F0),
              border: details.states.contains(WidgetState.focused)
                  ? Border.all(color: const Color(0xFF0F172A), width: 2)
                  : null,
            ),
            child: Text(
              action.label,
              style: TextStyle(
                color: action.isDestructiveAction
                    ? const Color(0xFFFFFFFF)
                    : const Color(0xFF0F172A),
              ),
            ),
          ),
          frameBuilder: (context, details, child) => DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(padding: const EdgeInsets.all(24), child: child),
          ),
        ),
      ),
    ),
  );
}
```

## App shell

A bar along the bottom of a phone, a rail from 600 and a sidebar from 1024, each destination with its own stack of pages. The destinations here carry glyphs of the design's own, drawn without an icon font: see "A look's app shell" in the README for `InkGlyphs`.

Parts: `RawAdaptiveShell.branches` (the mode for the width, a navigator per destination, the destinations' keys and meaning), `destinationBuilder` (each destination's face), `navigationBuilder` (the bar, rail or sidebar round them).

| | Part |
| --- | --- |
| Paints | `destinationBuilder` for each destination's states and mode, and `navigationBuilder` for the bar, rail or sidebar. |
| Takes taps | Each destination, which the shell presses; one tab stop for them all, the arrows along them, F6 to the page. |
| Sets the cursor | Each destination: the click cursor. |
| Carries semantics | The shell: a bar or a header is a tab bar and its destinations tabs, a rail or a sidebar the navigation menu; the selected one says so. |

It imports `ink_glyphs.dart`: save the README's glyphs sample (`InkGlyphs`, `inkDestinations` and `InkGlyph`, in "A
look's app shell") under that name beside it.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ink_glyphs.dart';

/// The app's shell: a bar on a phone, a rail from 600, a sidebar from 1024,
/// each destination drawn with its glyph and label.
class NotesShell extends StatefulWidget {
  const NotesShell({super.key, required this.branches});

  /// Each destination's first page, in [inkDestinations]' order.
  final List<WidgetBuilder> branches;

  @override
  State<NotesShell> createState() => _NotesShellState();
}

class _NotesShellState extends State<NotesShell> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return RawAdaptiveShell.branches(
      destinations: inkDestinations,
      branches: widget.branches,
      selectedIndex: _selected,
      onDestinationSelected: (index) => setState(() => _selected = index),
      modeForWidth: (width) =>
          RawNavigationMode.fromWidth(width, sidebar: 1024),
      destinationBuilder: (context, destination, details) {
        final color = details.states.contains(WidgetState.selected)
            ? const Color(0xFF2563EB)
            : const Color(0xFF334155);
        final wide = details.mode == RawNavigationMode.sidebar;
        return Padding(
          padding: const EdgeInsets.all(8),
          child: Flex(
            direction: wide ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            spacing: wide ? 12 : 4,
            children: [
              IconTheme.merge(
                data: IconThemeData(color: color),
                child: destination.icon,
              ),
              Text(destination.label, style: TextStyle(color: color)),
            ],
          ),
        );
      },
      navigationBuilder: (context, details) => switch (details.mode) {
        RawNavigationMode.bar || RawNavigationMode.top => SafeArea(
          child: Row(
            children: [
              for (final destination in details.destinations)
                Expanded(child: destination),
            ],
          ),
        ),
        RawNavigationMode.rail || RawNavigationMode.sidebar => SizedBox(
          width: details.mode == RawNavigationMode.rail ? 80 : 240,
          child: SafeArea(child: Column(children: details.destinations)),
        ),
      },
    );
  }
}
```
