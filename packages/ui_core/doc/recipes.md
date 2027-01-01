# Recipes

Thirteen controls most designs need, each built from ui_core's parts with a visible design of your own. Each recipe names its parts and
says which of them paints, which takes taps, which sets the mouse cursor and which carries what a screen reader hears.
Copy one into your design's folder and repaint it: the colours here are placeholders for your theme's (see [Start
an app](app_setup.md) for a theme of your own).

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
          // RawCapCenter.capHeightFactor has the common typefaces.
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
      // The field's own height, which a pointer's 24 px minimum would not give.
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

Parts: one `RawButton` round the row with `role: RawButtonRole.toggleSwitch`, a `RawControlBox` for the row's height, and a track that only paints.

| | Part |
| --- | --- |
| Paints | The button's builder: the row's hover and focus, and the track and its thumb for on, off and disabled. |
| Takes taps | The `RawButton`: anywhere on the row; Space and Enter flip it from the keyboard. |
| Sets the cursor | The `RawButton`: the click cursor; while it is off it defers to what is under it. |
| Carries semantics | The `RawButton`: one node, a switch with its on or off state (`checked`; the switch role drops the button role), named by the row's words. |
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
      role: RawButtonRole.toggleSwitch,
      checked: value,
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

/// The switch's visible box: paint only, the row takes the taps.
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

Parts: `RawSlider` (presses and drags become values; the keyboard, focus, the cursor and what a screen reader hears), and a track and a thumb of your own, which only paint.

| | Part |
| --- | --- |
| Paints | The track builder (the rail between the thumb's ends of travel, `details.inset` in from each end, filled up to `details.fraction` from its start) and the thumb builder (the thumb for `details.thumbStates`: focused, hovered over the thumb, pressed and dragged, disabled). |
| Takes taps | The slider: a press sends the thumb under the pointer and a drag moves it, as Material's `Slider`; a press focuses it without showing focus. The arrows, Page Up and Page Down, Home and End step it. |
| Sets the cursor | The slider, one cursor from its state as Material's `Slider` resolves one: click over the track, grab over the thumb, grabbing for the whole drag whatever part the pointer crosses, the basic arrow when off. |
| Carries semantics | The slider: one slider node with the label, the value as a percentage (or `semanticFormatterCallback`'s words), and the values Increase and Decrease reach. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesSlider extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return RawSlider(
      value: value,
      onChanged: onChanged,
      semanticLabel: label,
      // The thumb's box: 20 along the track, 40 across (the slider's
      // height, and the target a finger hits).
      thumbSize: const Size(20, 40),
      // The rail runs between the thumb's two ends of travel, filled from
      // its start (its right in right to left) up to the value.
      trackBuilder: (context, details) => Center(
        child: Container(
          height: 4,
          margin: EdgeInsets.symmetric(horizontal: details.inset),
          color: const Color(0xFFCBD5E1),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: details.fraction,
            heightFactor: 1,
            child: ColoredBox(
              color: details.enabled
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, details) {
        final states = details.thumbStates;
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: states.contains(WidgetState.disabled)
                ? const Color(0xFF94A3B8)
                : const Color(0xFF2563EB),
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
        );
      },
    );
  }
}
```

## Progress bar

How far a task has got, or a run sweeping the track while it can't say.

Parts: `RawProgress` (when it shows, and what a screen reader hears), and a bar of your own, which only paints.

| | Part |
| --- | --- |
| Paints | The builder: the track, filled up to `details.fraction` from its start, or the sweep while `details.indeterminate` (still under reduced motion). |
| Takes taps | Nothing: it is a status, not a control. |
| Sets the cursor | Nothing. |
| Carries semantics | `RawProgress`, as Material's progress indicators: a progress bar named by the label with its percentage, or a loading spinner while the value is unknown (in a browser a text). It shows nothing until `delay` has passed, so a quick task never flashes a bar, and once shown stays `minimumShow`. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesProgressBar extends StatefulWidget {
  const NotesProgressBar({super.key, required this.label, this.value});

  final String label;

  // How far, 0 to 1; null while the task can't say.
  final double? value;

  @override
  State<NotesProgressBar> createState() => _NotesProgressBarState();
}

class _NotesProgressBarState extends State<NotesProgressBar>
    with SingleTickerProviderStateMixin {
  // A run that sweeps along the track while the value is unknown.
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(NotesProgressBar old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value == null && !still) {
      if (!_sweep.isAnimating) _sweep.repeat();
    } else {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.label,
      // A quick task shows no bar at all; one that shows stays long enough
      // to read.
      delay: const Duration(milliseconds: 150),
      minimumShow: const Duration(milliseconds: 500),
      builder: (context, details) => Container(
        height: 4,
        color: const Color(0xFFCBD5E1),
        alignment: AlignmentDirectional.centerStart,
        child: details.indeterminate
            ? AnimatedBuilder(
                animation: _sweep,
                builder: (context, _) => FractionallySizedBox(
                  widthFactor: 0.3,
                  heightFactor: 1,
                  alignment: AlignmentDirectional(_sweep.value * 2 - 1, 0),
                  child: const ColoredBox(color: Color(0xFF2563EB)),
                ),
              )
            : FractionallySizedBox(
                widthFactor: details.fraction,
                heightFactor: 1,
                child: const ColoredBox(color: Color(0xFF2563EB)),
              ),
      ),
    );
  }
}
```

## Segmented choice

One choice of three in even segments across the row. With `multiSelectionEnabled` it is a toolbar's set of toggles instead.

Parts: `RawSegmentedButton` (one tab stop for the group, the arrows between its items, each item a pressable), its `layoutBuilder` (here a `Row` of `Expanded`, for even shares) and its `itemBuilder` (each item's visible box).

| | Part |
| --- | --- |
| Paints | `itemBuilder` for each item's states (selected, focused, hovered, pressed, disabled), and your frame round the group. |
| Takes taps | Each item, at least `minimumSize` (40 by 40) whatever its visible size. |
| Sets the cursor | Each item: the click cursor. |
| Carries semantics | The group, a radio group named `semanticLabel`; each item a radio named by its text or `labelOf`. |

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

Each item gets the constraints its layout gives it, and its visible box is given loose constraints up to the item's size, centred: a box drawn edge to edge sizes itself to what it is offered (`width: double.infinity`). `RawSegmentedButton.layoutBuilder`'s doc has the details.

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

## Pagination

Pages of a long list: the way back, the pages near this one with the first and the last, the way on.

Parts: `RawPagination` (a key for each page and each way, the window of pages it shows, focus and what a screen reader hears), and widgets of your own, which only paint.

| | Part |
| --- | --- |
| Paints | The item builder (each page's key for `details.states` and `details.current`, and each gap's mark) and the step builder (the ways back and on, off at the ends). A `layoutBuilder` lays them out; by default they stand in a row. |
| Takes taps | Each key: a press goes to its page; the current page takes the press and stays. `RawPageWindow` decides which pages show (here the first, the last, this page and one on each side, with a run that folds into a gap). |
| Sets the cursor | Each key: click, the basic arrow when off. |
| Carries semantics | Each key, a button named by its position ("3 of 12"), the current one selected; the gaps say nothing; the bar is navigation named by `semanticLabel`. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesPagination extends StatelessWidget {
  const NotesPagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
  });

  // The page shown, from 0, of count.
  final int page;
  final int count;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return RawPagination(
      page: page,
      count: count,
      onChanged: onChanged,
      semanticLabel: 'Pages',
      itemBuilder: (context, details) {
        final item = details.item;
        if (item.isGap) {
          return const SizedBox(width: 32, child: Center(child: Text('…')));
        }
        final states = details.states;
        return Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: details.current
                ? const Color(0xFF2563EB)
                : states.contains(WidgetState.hovered)
                ? const Color(0xFFE2E8F0)
                : null,
            borderRadius: BorderRadius.circular(8),
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
          child: Text(
            '${item.first + 1}',
            style: TextStyle(
              color: details.current
                  ? const Color(0xFFFFFFFF)
                  : details.enabled
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF94A3B8),
            ),
          ),
        );
      },
      // The way back and the way on, off at the ends; the angle quotes
      // mirror in right to left.
      stepBuilder: (context, details) => SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Text(
            details.step == RawPageStep.previous ? '‹' : '›',
            style: TextStyle(
              color: details.enabled
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Dialog

An alert that asks before discarding, answered by its actions.

Parts: `RawModalDialogRoute` (the barrier, focus kept inside, Escape and back to close, the route's name and role) and `RawAlertDialog` (title and content that scroll over actions that stay, side by side or stacked when they do not fit, focus on the safe action as it opens).

| | Part |
| --- | --- |
| Paints | `frameBuilder` (the surface), `titleBuilder`, `actionBuilder` (each action's visible box, for its states), the content you give, and the route's `barrierColor`; the route's builder moves it in from `details.animation`. |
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
          // The dialog presses each action; this paints it.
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

A bar along the bottom of a phone, a rail from 600 and a sidebar from 1024, each destination with its own stack of pages. The destinations here carry glyphs of the design's own, drawn without an icon font: see [App shell](shell.md) for `InkGlyphs`.

Parts: `RawAdaptiveShell.branches` (the mode for the width, a navigator per destination, the destinations' keys and meaning), `destinationBuilder` (each destination's visible box), `navigationBuilder` (the bar, rail or sidebar round them).

| | Part |
| --- | --- |
| Paints | `destinationBuilder` for each destination's states and mode, and `navigationBuilder` for the bar, rail or sidebar. |
| Takes taps | Each destination, which the shell presses; one tab stop for them all, the arrows along them, F6 to the page. |
| Sets the cursor | Each destination: the click cursor. |
| Carries semantics | The shell: a bar or a header is a tab bar and its destinations tabs, a rail or a sidebar the navigation menu; the selected one says so. |

It imports `ink_glyphs.dart`: save the glyphs sample (`InkGlyphs`, `inkDestinations` and `InkGlyph`, in
[App shell](shell.md)) under that name beside it.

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
        // On a phone held sideways it scrolls, clear of the notch.
        RawNavigationMode.rail ||
        RawNavigationMode.sidebar => RawNavigationSafeArea(
          child: SizedBox(
            width: details.mode == RawNavigationMode.rail ? 80 : 240,
            child: SafeArea(
              child: SingleChildScrollView(
                primary: false,
                child: Column(children: details.destinations),
              ),
            ),
          ),
        ),
      },
    );
  }
}
```

## Select

A labelled field that opens its options in a popover under it, checked by the form and showing an error the server
sends back.

Parts: `RawFormField` (the value, its validation, the server's error through `forceErrorText`, focus on a failed submit), `RawInputDecorator` (the label and the error round the field), `RawSelect` (the list's opening and closing, the keyboard in it, the choice, the focus given back to the field) and `RawSelectPresentation.popover` (where the list appears; `RawSelectPresentation.route` puts it in a sheet or a dialog instead).

| | Part |
| --- | --- |
| Paints | `fieldBuilder` (the field's visible box for its states, open or shut), `optionBuilder` (each option for its states: selected, disabled, highlighted), the popover's `surfaceBuilder` round the list, and the decorator's builder round the field. |
| Takes taps | The field's `RawButton`, which `toggle` opens and shuts; each option, which the select presses; a tap outside the list shuts it. |
| Sets the cursor | The field and each option: the click cursor (`RawSelect.mouseCursor` for the options). |
| Carries semantics | The field: a button, collapsed or expanded, named by the decorator's label, its value the choice and its hint the error; each option a button, selected or not. |

On the field, Enter, Space, Down or Up opens the list on the chosen option; in it, Up and Down go round the ends past
disabled options, Home and End go to the first and last, typed letters go to the option they start, Enter chooses and
Escape shuts it unchanged.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A labelled select in a form: its options in a popover under it, and an
/// error from the form's check or from the server.
class NotesSelect extends StatefulWidget {
  const NotesSelect({
    super.key,
    required this.label,
    required this.options,
    this.initialValue,
    this.onChanged,
    this.serverError,
    this.validator,
  });

  final String label;
  final List<String> options;
  final String? initialValue;
  final ValueChanged<String>? onChanged;

  /// What the server said of the value (a folder that is full): the field's
  /// error while it is set.
  final String? serverError;
  final FormFieldValidator<String>? validator;

  @override
  State<NotesSelect> createState() => _NotesSelectState();
}

class _NotesSelectState extends State<NotesSelect> {
  // One node for the field: the select's field takes it, the label's tap
  // and a failed submit move focus to it, and the list gives it back.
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
      initialValue: widget.initialValue,
      forceErrorText: widget.serverError,
      validator: widget.validator,
      builder: (field) => RawInputDecorator(
        labelText: widget.label,
        errorText: field.errorText,
        focusNode: _focus,
        builder: (context, parts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [?parts.label, parts.control, ?parts.error],
        ),
        child: RawSelect<String>(
          options: widget.options,
          value: field.value,
          focusNode: _focus,
          onChanged: (value) {
            field.didChange(value);
            widget.onChanged?.call(value);
          },
          fieldBuilder: (context, select) => RawButton(
            focusNode: select.focusNode,
            onPressed: select.toggle,
            expanded: select.isOpen,
            semanticValue: select.label,
            builder: (context, states, _) => Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: field.hasError
                      ? const Color(0xFFB91C1C)
                      : states.contains(WidgetState.focused) || select.isOpen
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF94A3B8),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      select.label ?? 'Choose',
                      style: TextStyle(
                        color: select.label == null
                            ? const Color(0xFF64748B)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Text(select.isOpen ? '▴' : '▾'),
                ],
              ),
            ),
          ),
          presentation: RawSelectPresentation.popover(
            surfaceBuilder: (context, info, menu) => Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFCBD5E1)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: menu.buildList(context),
            ),
          ),
          optionBuilder: (context, option, states) => Container(
            constraints: const BoxConstraints(minHeight: 36),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color:
                states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.hovered)
                ? const Color(0xFFE2E8F0)
                : null,
            child: Text(
              option,
              style: TextStyle(
                color: states.contains(WidgetState.disabled)
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF0F172A),
                fontWeight: states.contains(WidgetState.selected)
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Disclosure

Questions that open one at a time, each answer under its question: an accordion of disclosures.

Parts: `RawAccordion` (which ones are open: one at a time here with `multiple: false`; `collapsible: false` keeps one open) and `RawDisclosure` (a header that opens and shuts the region under it, on its `motion`, and the focus moved to the header when a shut would strand it).

| | Part |
| --- | --- |
| Paints | `headerBuilder` (the header's visible box; `details.isExpanded` turns the chevron as the press lands), `bodyBuilder` (the answer, moved by `details.animation`) and, given, `layoutBuilder` (how the two stand); the accordion paints nothing. |
| Takes taps | The header's `RawButton`, which `details.toggle` opens and shuts; the accordion shuts the open one as another opens. |
| Sets the cursor | The header: the click cursor. |
| Carries semantics | The header: a heading and a button, expanded or collapsed, that controls the answer's region, named by `regionLabel`. A shut answer is gone from the screen reader and the keyboard at once, while it still folds away. |

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Questions that open one at a time, each answer under its question.
class NotesFaq extends StatelessWidget {
  const NotesFaq({super.key, required this.entries});

  /// Each question and its answer.
  final Map<String, String> entries;

  @override
  Widget build(BuildContext context) {
    return RawAccordion<String>(
      multiple: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(key: question, value: answer) in entries.entries)
            RawDisclosure(
              value: question,
              heading: true,
              regionLabel: question,
              headerBuilder: (context, details) => RawButton(
                onPressed: details.toggle,
                semanticLabel: question,
                excludeSemantics: true,
                builder: (context, states, _) => Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: states.contains(WidgetState.hovered)
                        ? const Color(0xFFF1F5F9)
                        : null,
                    border: states.contains(WidgetState.focused)
                        ? Border.all(color: const Color(0xFF2563EB), width: 2)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          question,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      AnimatedRotation(
                        turns: details.isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Text('▾'),
                      ),
                    ],
                  ),
                ),
              ),
              bodyBuilder: (context, details) => SizeTransition(
                sizeFactor: details.animation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Text(answer),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
```

## Sheet that keeps a draft

A bottom sheet that a drag, a tap outside, Escape or Back leave open while it holds unsaved words, so only its own
actions close it.

Parts: `RawBottomSheetRoute` (the panel, its drag, the barrier, Escape and Back) and its `onOpenChangeRequested`, which hears each close a person asks for, with what asked (`RawOpenChangeReason`), and refuses it by returning false. `RawPopover`, `RawModalRoute`, `RawSideSheetRoute`, `RawSheetRoute`, `RawContextMenu` and `RawSplitButton` take the same callback.

| | Part |
| --- | --- |
| Paints | The route's `builder` (the panel) and its `barrierColor`; each action's visible box. |
| Takes taps | Each action, whose `details.close` asks with `RawOpenChangeReason.close`; the barrier (`outsidePress`) and a drag (`drag`, refused: the panel springs back) ask too. |
| Sets the cursor | Each action: the click cursor. |
| Carries semantics | The route: a sheet named by `semanticLabel`, whose dismiss action asks as Escape does. |

Refused, nothing moves and the focus stays where it is: say in the sheet what closes it, as here.

```dart
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A sheet holding a draft: while the draft has words, a drag, a tap
/// outside, Escape and Back leave it open, and only its own Save and
/// Discard close it.
Future<void> showDraftSheet(BuildContext context, TextEditingController draft) {
  return Navigator.of(context).push(
    RawBottomSheetRoute<void>(
      semanticLabel: 'Draft',
      onOpenChangeRequested: (request) =>
          request.reason == RawOpenChangeReason.close || draft.text.isEmpty,
      builder: (context, details) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFFFFFFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(draft.text),
              const Text('Save or discard the draft to close it.'),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  for (final (label, discard) in const [
                    ('Discard', true),
                    ('Save', false),
                  ])
                    RawButton(
                      onPressed: () {
                        if (discard) draft.clear();
                        details.close();
                      },
                      builder: (context, states, _) => Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: discard
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF2563EB),
                          border: states.contains(WidgetState.focused)
                              ? Border.all(color: const Color(0xFF0F172A))
                              : null,
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: discard
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
```
