import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/selection.dart';
import '../material/resting.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'editing.dart';
import 'field_rows.dart';

/// The space before the text of a field, with and without an error.
const double kFieldNotchRoom = 14;

/// How far the bands around a field in a card reach past the field.
const double kFieldWindowRim = 12;

/// A label, a help text and an error text for a control that has none, such as
/// a slider or your own.
///
/// Polariscope's fields already have them.
///
/// ```dart
/// PolariscopeField(labelText: 'Volume', child: PolariscopeSlider(value: volume, onChanged: setVolume))
/// ```
///
/// {@category Inputs}
class PolariscopeField extends StatelessWidget {
  /// [child] with a label, a help text and an error text.
  const PolariscopeField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control.
  final Widget child;

  /// The label above it, which is also its name for a screen reader.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText].
  final String? errorText;

  /// Whether it must be filled in. The label then has a star.
  final bool required;

  /// Whether the label and texts look enabled. Disable the control itself too.
  /// When false, no error shows.
  final bool enabled;

  /// The focus node of the control. A press on the label then gives it the
  /// focus.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and the control as one. See
  /// `RawInputDecorator.mergeSemantics`.
  final bool? mergeSemantics;

  @override
  Widget build(BuildContext context) {
    // The words round the control stand on the page.
    final theme = pageThemeOf(context);
    final c = theme.colors;
    return RawInputDecorator(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: mergeSemantics,
      child: child,
      builder: (context, parts) {
        final error = parts.error;
        final message = error ?? parts.helper;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (parts.label case final name?)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.small.copyWith(
                    color: enabled ? c.inkSoft : c.inkFaint,
                    fontVariations: const [FontVariation.weight(560)],
                  ),
                  child: parts.required
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: name),
                            const ExcludeSemantics(child: Text(' *')),
                          ],
                        )
                      : name,
                ),
              ),
            parts.control,
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (error != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: PolariscopeIcon(
                          PolariscopeIcons.error,
                          size: 16,
                          color: c.danger,
                        ),
                      ),
                      const Gap(6),
                    ],
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.small.copyWith(
                          color: error != null ? c.danger : c.inkSoft,
                        ),
                        child: message,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The old name of [PolariscopeField]: its [label] is `labelText` there, and
/// its [window] is `child`.
///
/// `dart fix --apply` replaces it.
///
/// {@category Inputs}
@Deprecated(
  'Use PolariscopeField. This was deprecated in polariscope_ui 5.0.0.',
)
class FieldFrame extends StatelessWidget {
  /// A field frame around [window].
  const FieldFrame({
    super.key,
    required this.label,
    required this.window,
    required this.helperText,
    required this.errorText,
    required this.enabled,
    this.focusNode,
  });

  /// The label above the control.
  final String? label;

  /// The control.
  final Widget window;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => PolariscopeField(
    labelText: label,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    focusNode: focusNode,
    child: window,
  );
}

/// The box of a field, around its text.
class FieldWindow extends StatelessWidget {
  /// The box around [child].
  const FieldWindow({
    super.key,
    required this.focused,
    required this.enabled,
    required this.error,
    required this.child,
    this.typing = false,
    this.minHeight = 46,
    this.kind,
  });

  /// Whether it has the focus. A field that isn't for [typing] shows it only
  /// after a key.
  final bool focused;

  /// Whether text is typed in it. It then always shows the focus.
  final bool typing;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it has an error.
  final bool error;

  /// What is in the box.
  final Widget child;

  /// The least height.
  final double minHeight;

  /// The type of the field, such as `PolariscopeTextField`, which
  /// [PolariscopeThemeData.merges] uses.
  final Object? kind;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final r = theme.shapes.field;
    final pane = Calm(
      share: 0.6,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: child,
      ),
    );
    final plate = Relief.maybeOf(context);
    if (plate != null && enabled) {
      // On a plate the window is a hole cut through it: its stress lives in
      // the plate's plastic round the hole, and the page shows through.
      return Moulding(
        kind: kind,
        mould: Mould(
          ground: plate,
          shape: MouldShape.window,
          rim: kFieldWindowRim,
          radius: r,
          notch: error,
        ),
        focused: focused,
        typing: typing,
        relieve: false,
        // The tint plate lies over the hole as over a part's face: the pane
        // takes its colour, and the words a halo of it.
        child: Builder(
          builder: (context) {
            final face = polariscopeTintedFace(
              c.stage,
              opticsOf(context),
              Moulding.focusOf(context),
            );
            return DecoratedBox(
              decoration: BoxDecoration(
                color: face,
                borderRadius: BorderRadius.circular(r),
              ),
              child: Relief(ground: face, child: pane),
            );
          },
        ),
      );
    }
    return Moulding(
      kind: kind,
      mould: Mould(
        ground: enabled ? c.stage : c.annealed,
        radius: r,
        annealed: !enabled,
        notch: error,
      ),
      focused: focused,
      typing: typing,
      enabled: enabled,
      relieve: false,
      child: Builder(
        builder: (context) => Relief(
          ground: enabled
              ? polariscopeTintedFace(
                  c.stage,
                  opticsOf(context),
                  Moulding.focusOf(context),
                )
              : c.annealed,
          child: pane,
        ),
      ),
    );
  }
}

/// A text field with a label above it and a help or error text below.
///
/// ```dart
/// PolariscopeTextField(label: 'Title', hintText: 'What are you working on?')
/// ```
///
/// {@category Inputs}
class PolariscopeTextField extends StatelessWidget {
  /// A text field.
  const PolariscopeTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.suggestion,
    this.inputFormatters,
    this.autofillHints = const <String>[],
    this.leading,
    this.trailing,
    this.contextMenuBuilder = PolariscopeTextSelectionMenu.editable,
    this.semanticLabel,
    this.style,
  });

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// The name for a screen reader, when there is no [label].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it; null when there is no error.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The kind of keyboard to show, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses Enter, or the button for done on an on-screen
  /// keyboard, before [onSubmitted]. With it the field keeps the focus; without
  /// it, it gives the focus up.
  final VoidCallback? onEditingComplete;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows. When null, a field with more than one of
  /// [maxLines] has space for three.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret. Tab takes all of it, Alt (Ctrl on
  /// Windows) with the arrow key one word, and Escape hides it. A phone shows a
  /// button.
  final String? suggestion;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can fill in.
  final Iterable<String> autofillHints;

  /// An icon before the text.
  final Widget? leading;

  /// Something after the text, such as a button to clear it or a unit.
  final Widget? trailing;

  /// Builds the menu for selected text; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its style, over [PolariscopeThemeData.textFieldStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `minimumSize` sets the height.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).textFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final style = theme.textTheme.body.copyWith(
      color: enabled ? c.ink : c.annealedInk,
    );
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize ?? 15) *
        (style.height ?? 22 / 15);
    final look = RawStyleOf([this.style, theme.textFieldStyle], const {});
    final room = fieldRoom(theme.density);
    final several = (maxLines ?? 2) > 1;
    // What stands beside the words, a key with its reach too, is as high as a
    // field of one line at most, which is this high: the window is no taller with
    // it. Over several lines, what stands at the start keeps to the first and what
    // stands at the end to the last.
    final one = math.max(line + 2 * room, heightOf(context, look, 46));
    // Room for several lines, unless it is told how few it begins with.
    final high = heightOf(context, look, minLines == null && several ? 84 : 46);
    Widget beside(Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: several ? one : 0, maxHeight: one),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: RawTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hintText,
        errorText: errorText,
        enabled: enabled,
        readOnly: readOnly,
        obscureText: obscureText,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        onSubmitted: onSubmitted,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        suggestion: suggestion,
        suggestionStyle: TextStyle(color: c.inkFaint),
        suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
        inputFormatters: inputFormatters,
        autofillHints: autofillHints,
        style: style,
        cursorColor: c.ink,
        cursorErrorColor: c.danger,
        selectionColor: c.ink.withValues(alpha: 0.22),
        contextMenuBuilder: contextMenuBuilder,
        builder: (context, field) => FieldWindow(
          kind: PolariscopeTextField,
          focused: field.states.contains(WidgetState.focused),
          typing: true,
          enabled: enabled,
          error: field.states.contains(WidgetState.error),
          minHeight: high,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              kFieldNotchRoom,
              0,
              // A combobox's arrow stands where a select's does.
              trailing is ListArrow ? 10 : 14,
              0,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: c.inkSoft, size: 20),
              child: Row(
                crossAxisAlignment: several
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: several ? high : 0,
                      ),
                      child: Row(
                        crossAxisAlignment: several
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          if (leading case final leading?) ...[
                            beside(leading),
                            const Gap(10),
                          ],
                          Expanded(
                            // Its words, typed or hinted, are relieved to the
                            // pane like a key's: a press at them never runs
                            // through them. A name for a screen reader joins
                            // the entry's own node.
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: several ? (one - line) / 2 : room,
                              ),
                              child: Semantics(
                                label: label == null ? semanticLabel : null,
                                child: ReliefEditable(
                                  child: RawTextFieldHint(
                                    field: field,
                                    // The hint stands on the editable line's
                                    // own strut, so an empty field with a hint
                                    // is as tall as one with a value.
                                    // Suggested words stand where it would.
                                    hint: ReliefText(
                                      field.suggested != null
                                          ? ''
                                          : field.hintText ?? '',
                                      style: TextStyle(color: c.inkSoft),
                                      strutStyle: StrutStyle.fromTextStyle(
                                        field.style ?? style,
                                        forceStrutHeight: true,
                                      ),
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
                  if (trailing case final trailing?) ...[
                    const Gap(8),
                    beside(trailing),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small key with an arrow.
class _TakeKey extends StatelessWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: SizedBox(
            // No taller than a line of the text.
            height: 22,
            width: touch ? 36 : null,
            child: Moulding(
              mould: Mould(
                ground: groundOf(context),
                radius: cornerOf(PolariscopeTheme.of(context), 6),
              ),
              core: 8,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: touch ? 0 : 7),
                child: Center(
                  widthFactor: touch ? null : 1,
                  child: touch
                      ? IconTheme.merge(
                          data: IconThemeData(
                            color: c.ink,
                            size: 16,
                            applyTextScaling: false,
                          ),
                          child: theme.glyphs.build(context, RawGlyph.forward),
                        )
                      : MediaQuery.withNoTextScaling(
                          child: ReliefText(
                            'Tab',
                            style: theme.textTheme.caption,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An option of a [PolariscopeSelect].
///
/// {@category Inputs}
@immutable
class PolariscopeSelectItem<T> {
  /// The option [value], with [label].
  const PolariscopeSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list of options to choose one from.
///
/// {@category Inputs}
class PolariscopeSelect<T extends Object> extends StatelessWidget {
  /// A select with [items] and [value] chosen.
  const PolariscopeSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  /// The options, in order.
  final List<PolariscopeSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? label;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  String _label(T v) => items.firstWhere((i) => i.value == v).label;

  /// Its style, over [PolariscopeThemeData.selectStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and
  /// `minimumSize`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `minimumSize` sets the height.
  final PolariscopeStyle? style;

  /// The style of its list, over [PolariscopeThemeData.menuStyle].
  final PolariscopeStyle? menuStyle;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).selectStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.selectStyle], const {});
    final enabled = onChanged != null;
    return PolariscopeField(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: RawSelect<T>(
        options: [for (final i in items) i.value],
        value: value,
        onChanged: onChanged,
        // The arrow keys go on from the value, as in a combobox's list.
        pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
        focusNode: focusNode,
        semanticLabel: label,
        displayStringForOption: _label,
        isOptionEnabled: (o) => items.firstWhere((i) => i.value == o).enabled,
        presentation: RawSelectPopover<T>(
          placement: const RawPopoverPlacement(gap: 6),
          surfaceBuilder: (context, info, menu) => AppContent(
            child: PolariscopeMenuSurface(
              animation: info.animation,
              style: menuStyle,
              child: PolariscopeFieldRows(
                child: menu.buildList(
                  context,
                  padding: const EdgeInsets.all(6),
                ),
              ),
            ),
          ),
        ),
        optionBuilder: (context, option, states) => PolariscopeMenuItem(
          label: _label(option),
          states: states,
          chosen: option == value,
          selected: option == value,
        ),
        fieldBuilder: (context, field) => RawButton(
          focusNode: field.focusNode,
          onPressed: enabled ? field.toggle : null,
          expanded: field.isOpen,
          semanticValue: field.label,
          isError: errorText != null,
          builder: (context, states, _) => FieldWindow(
            kind: PolariscopeSelect,
            focused: focusedIn(states) || field.isOpen,
            enabled: enabled,
            error: errorText != null,
            minHeight: oneLineField(context, look),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                kFieldNotchRoom,
                0,
                10,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ReliefText(
                      field.label ?? hintText ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body.copyWith(
                        color: !enabled
                            ? c.annealedInk
                            : field.label == null
                            ? c.inkSoft
                            : c.ink,
                      ),
                    ),
                  ),
                  ListArrow(
                    RawGlyph.dropdown,
                    up: field.isOpen,
                    enabled: enabled,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The panel of an open menu, around its rows.
///
/// {@category Inputs}
class PolariscopeMenuSurface extends StatelessWidget {
  /// A panel with [child].
  const PolariscopeMenuSurface({
    super.key,
    required this.child,
    this.animation,
    this.style,
  });

  /// The rows.
  final Widget child;

  /// The animation of the popover that opens it.
  final Animation<double>? animation;

  /// Its style, over [PolariscopeThemeData.menuStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `borderRadius`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, PolariscopeTheme.of(context).menuStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    Widget plate = Moulding(
      mould: Mould(ground: c.raised, radius: theme.shapes.control, plate: true),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200),
        child: child,
      ),
    );
    final a = animation;
    if (a != null) {
      // It drops from its anchor rather than growing: text under a changing
      // scale is drawn at a new size every frame.
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: const Offset(0, -0.03), end: Offset.zero),
        ),
        child: plate,
      );
    }
    return plate;
  }
}

/// A row in a menu.
///
/// {@category Inputs}
class PolariscopeMenuItem extends StatelessWidget {
  /// A row with [label].
  const PolariscopeMenuItem({
    super.key,
    required this.label,
    required this.states,
    this.labelWidget,
    this.chosen = false,
    this.selected = false,
    this.icon,
    this.shortcut,
    this.submenu = false,
    this.destructive = false,
  });

  /// The label.
  final String label;

  /// Shown instead of [label].
  final Widget? labelWidget;

  /// Its states, from the button that it is in.
  final Set<WidgetState> states;

  /// Whether it has a check mark.
  final bool chosen;

  /// Whether it is the chosen option, which gives it the colour of a selection.
  final bool selected;

  /// An icon before the label.
  final Widget? icon;

  /// Its keyboard shortcut, shown at the end (⌘D).
  final String? shortcut;

  /// Whether it opens a submenu, shown by an arrow at its end.
  final bool submenu;

  /// Whether the action destroys something. The text then has the colour of
  /// errors.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final off = disabledIn(states);
    final printed = selected && !off;
    final ink = off
        ? c.inkFaint
        : printed
        ? c.onKey
        : (destructive ? c.danger : c.ink);
    final keys = shortcut;
    // The row is plastic of its own: the pointer loads it where it rests,
    // the keyboard's row takes the tint plate, the selected one is printed.
    final ground = groundOf(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: theme.density.height(40, least: 24),
      ),
      child: MouldedItem(
        states: states,
        selected: printed,
        inset: 0,
        // One row of a list is marked: loaded under a mouse, quietly tinted
        // where the list opened, and tinted whole once a key moved there.
        marked: hoveredIn(states),
        hoverLoads: hoveredIn(states) || focusedIn(states),
        child: _RowRelief(
          ground: printed ? c.key : ground,
          printed: printed,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: PolariscopeFieldRows.insetOf(
                context,
                menu: 10,
                field: 8,
              ),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: ink, size: 18),
              child: Row(
                children: [
                  if (icon != null) ...[icon!, const Gap(10)],
                  Expanded(
                    child: switch (labelWidget) {
                      null => ReliefText(
                        label,
                        style: theme.textTheme.body.copyWith(color: ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      final own => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: relieved(
                          own,
                          theme.textTheme.body.copyWith(color: ink),
                        ),
                      ),
                    },
                  ),
                  if (keys != null) ...[
                    const Gap(16),
                    ReliefText(
                      keys,
                      style: theme.textTheme.small.copyWith(
                        color: off
                            ? c.inkFaint
                            : printed
                            ? c.onKey.withValues(alpha: kPrintedSoft)
                            : c.inkSoft,
                      ),
                    ),
                  ],
                  if (submenu) ...[
                    const Gap(8),
                    const PolariscopeIcon(
                      PolariscopeIcons.chevronEnd,
                      size: 16,
                    ),
                  ],
                  if (chosen) ...[
                    const Gap(8),
                    theme.glyphs.build(context, RawGlyph.check),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The content of a menu row, on a background of [ground].
class _RowRelief extends StatelessWidget {
  const _RowRelief({
    required this.ground,
    required this.printed,
    required this.child,
  });

  final Color ground;
  final bool printed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Relief(
    ground: printed
        ? ground
        : polariscopeTintedFace(
            ground,
            opticsOf(context),
            Moulding.focusOf(context),
          ),
    printed: printed,
    child: child,
  );
}
