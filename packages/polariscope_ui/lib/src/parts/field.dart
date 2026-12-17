import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/selection.dart';
import '../material/resting.dart';
import '../material/moulding.dart';
import '../material/item.dart';
import '../material/relief.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'editing.dart';
import '../material/merge.dart';

/// Where a field's text starts, with or without an error notch cut into
/// its start edge: the notch's stress gathers before it, so the text never
/// moves when an error comes or goes.
const double kFieldNotchRoom = 14;

/// How far the plastic round a window cut through a plate shows its
/// stress, outside the window's box.
const double kFieldWindowRim = 12;

/// A field's frame: its label above, the window, and its message below.
///
/// The frame is ui_core's [RawInputDecorator]: the control in the window is
/// named by [label] and carries [errorText] or [helperText] as its hint
/// (invalid while in error), as a screen reader and the web read it; the
/// frame draws the words.
class FieldFrame extends StatelessWidget {
  /// A frame of [window] under [label], over [errorText] or [helperText].
  const FieldFrame({
    super.key,
    required this.label,
    required this.window,
    required this.helperText,
    required this.errorText,
    required this.enabled,
    this.focusNode,
  });

  /// The words above the window.
  final String? label;

  /// The window: a [FieldWindow] round the field's own content.
  final Widget window;

  /// The message below, when there is no [errorText].
  final String? helperText;

  /// The error below, with its icon; the window cuts its notch for it.
  final String? errorText;

  /// Whether the field takes input; the label fades when not.
  final bool enabled;

  /// The control's focus: a tap on the label requests it.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    return RawInputDecorator(
      labelText: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: window,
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
                  child: name,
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

/// The pane a field's text shows through: clear plastic set into the page,
/// its stress inside its outline (an error notch cuts in from the start).
class FieldWindow extends StatelessWidget {
  /// A pane round [child]; its text starts [kFieldNotchRoom] in, with or
  /// without an error.
  const FieldWindow({
    super.key,
    required this.focused,
    required this.enabled,
    required this.error,
    required this.child,
    this.typing = false,
    this.minHeight = 46,
    this.kind,
    this.merge,
  });

  /// Whether it has the focus: shown when it came from a key, or always for
  /// a field typed into ([typing]).
  final bool focused;

  /// Whether text is typed into it: its focus shows however it came.
  final bool typing;

  /// Whether it takes input; annealed when not.
  final bool enabled;

  /// Whether an error notch is cut into its start edge.
  final bool error;

  /// What shows through the pane.
  final Widget child;

  /// Its least height.
  final double minHeight;

  /// The kind of field, as the theme's
  /// [PolariscopeThemeData.merges] names it: its widget type.
  final Object? kind;

  /// Whether the field, lying in a piece of plastic, is cut from it, or is a
  /// piece of its own; null leaves it to the nearest [PolariscopeMergeScope]
  /// and the theme.
  final PolariscopeMerge? merge;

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
        merge: merge,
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
      merge: merge,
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

/// A text field: a window cut through the plastic. Editing turns the
/// analyser; an error cuts a notch into its edge, where the stress gathers.
///
/// ```dart
/// PolariscopeTextField(label: 'Title', hintText: 'What are you working on?')
/// ```
///
/// {@category Inputs}
class PolariscopeTextField extends StatelessWidget {
  /// A field editing [controller]'s text.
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
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints = const <String>[],
    this.leading,
    this.trailing,
    this.contextMenuBuilder = PolariscopeTextSelectionMenu.editable,
    this.merge,
  });

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Its name, above it.
  final String? label;

  /// What shows while it is empty.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, under it; puts it in error.
  final String? errorText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether its text can be selected but not changed.
  final bool readOnly;

  /// Whether it hides what is typed (a password).
  final bool obscureText;

  /// Whether it takes focus when it appears.
  final bool autofocus;

  /// The keyboard it asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How it capitalises.
  final TextCapitalization textCapitalization;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on the keyboard's action.
  final ValueChanged<String>? onSubmitted;

  /// The most lines it shows.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// Formatters of what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill may put in it.
  final Iterable<String> autofillHints;

  /// An icon before the text.
  final Widget? leading;

  /// A control after the text (a clear button, a unit).
  final Widget? trailing;

  /// The menu over a selection: [PolariscopeTextSelectionMenu] unless
  /// given; null for none.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final style = theme.textTheme.body.copyWith(
      color: enabled ? c.ink : c.annealedInk,
    );
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: RawTextField(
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
        onSubmitted: onSubmitted,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        autofillHints: autofillHints,
        style: style,
        cursorColor: c.ink,
        cursorErrorColor: c.danger,
        selectionColor: c.ink.withValues(alpha: 0.22),
        contextMenuBuilder: contextMenuBuilder,
        builder: (context, field) => FieldWindow(
          kind: PolariscopeTextField,
          merge: merge,
          focused: field.states.contains(WidgetState.focused),
          typing: true,
          enabled: enabled,
          error: field.states.contains(WidgetState.error),
          minHeight: (maxLines ?? 2) > 1 ? 84 : 46,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              kFieldNotchRoom,
              12,
              14,
              12,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: c.inkSoft, size: 20),
              child: Row(
                crossAxisAlignment: (maxLines ?? 2) > 1
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (leading != null) ...[leading!, const Gap(10)],
                  Expanded(
                    // Its words, typed or hinted, are relieved to the pane
                    // like a key's: a press at them never runs through
                    // them.
                    child: ReliefEditable(
                      child: RawTextFieldHint(
                        field: field,
                        // The hint stands on the editable line's own strut,
                        // so an empty field with a hint is as tall as one
                        // with a value.
                        hint: ReliefText(
                          field.hintText ?? '',
                          style: TextStyle(color: c.inkSoft),
                          strutStyle: StrutStyle.fromTextStyle(
                            field.style ?? style,
                            forceStrutHeight: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing != null) ...[const Gap(8), trailing!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice of a [PolariscopeSelect].
///
/// {@category Inputs}
@immutable
class PolariscopeSelectItem<T> {
  /// A choice of [value] reading [label].
  const PolariscopeSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What choosing it gives.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A select: a window like a text field's showing the choice; pressed, a
/// plate of the choices opens under it.
///
/// {@category Inputs}
class PolariscopeSelect<T extends Object> extends StatelessWidget {
  /// A select of [items] with [value] chosen.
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
    this.merge,
  });

  /// The choices.
  final List<PolariscopeSelectItem<T>> items;

  /// The chosen value.
  final T? value;

  /// Called with the choice; null disables it.
  final ValueChanged<T>? onChanged;

  /// Its name, above it.
  final String? label;

  /// What shows while nothing is chosen.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, under it.
  final String? errorText;

  /// Its focus node.
  final FocusNode? focusNode;

  String _label(T v) => items.firstWhere((i) => i.value == v).label;

  /// Whether the part, lying in a piece of plastic (a card, a dialog, a
  /// sheet), is cut from it and shows its bands, or is a piece of its own;
  /// null leaves it to the nearest [PolariscopeMergeScope] and the theme's
  /// [PolariscopeThemeData.merges].
  final PolariscopeMerge? merge;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      window: RawSelect<T>(
        options: [for (final i in items) i.value],
        value: value,
        onChanged: onChanged,
        focusNode: focusNode,
        semanticLabel: label,
        displayStringForOption: _label,
        isOptionEnabled: (o) => items.firstWhere((i) => i.value == o).enabled,
        presentation: RawSelectPopover<T>(
          placement: const RawPopoverPlacement(gap: 6),
          surfaceBuilder: (context, info, menu) => PolariscopeMenuSurface(
            animation: info.animation,
            child: menu.buildList(context, padding: const EdgeInsets.all(6)),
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
            merge: merge,
            focused: focusedIn(states) || field.isOpen,
            enabled: enabled,
            error: errorText != null,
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
                  IconTheme.merge(
                    data: IconThemeData(
                      color: enabled ? c.inkSoft : c.annealedInk,
                      size: 20,
                    ),
                    child: theme.glyphs.build(context, RawGlyph.dropdown),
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

/// A menu's plate: a select's list, a context menu.
///
/// {@category Inputs}
class PolariscopeMenuSurface extends StatelessWidget {
  /// A plate holding [child], set down with [animation]: it drops the last
  /// few percent from its anchor, unloaded until a pointer is on it (no
  /// fade: the material keeps its one program).
  const PolariscopeMenuSurface({
    super.key,
    required this.child,
    this.animation,
  });

  /// The menu's items.
  final Widget child;

  /// Its opening, or null when shown at once.
  final Animation<double>? animation;

  @override
  Widget build(BuildContext context) {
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

/// A row of a menu: hovered or reached by the keyboard, it is lit; the
/// chosen one carries a check.
///
/// {@category Inputs}
class PolariscopeMenuItem extends StatelessWidget {
  /// A row reading [label] in [states].
  const PolariscopeMenuItem({
    super.key,
    required this.label,
    required this.states,
    this.chosen = false,
    this.selected = false,
    this.icon,
    this.shortcut,
    this.submenu = false,
    this.destructive = false,
  });

  /// Its words.
  final String label;

  /// Its states from the menu.
  final Set<WidgetState> states;

  /// Whether it is checked: a check mark at the end.
  final bool chosen;

  /// Whether it is the selected option of a choice (a select's value):
  /// printed in the key ink, as every selected item is.
  final bool selected;

  /// An icon before the words.
  final Widget? icon;

  /// The keys that do it too, as words (`Ctrl+S`), at the end.
  final String? shortcut;

  /// Whether it opens a submenu: a chevron at the end.
  final bool submenu;

  /// Whether it destroys something: its words in the danger ink.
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
    final face = printed
        ? c.key
        : focusedIn(states) && !off
        ? polariscopeTintedFace(ground, opticsOf(context), 1)
        : ground;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: MouldedItem(
        states: states,
        selected: printed,
        inset: 0,
        child: Relief(
          ground: face,
          printed: printed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: IconTheme.merge(
              data: IconThemeData(color: ink, size: 18),
              child: Row(
                children: [
                  if (icon != null) ...[icon!, const Gap(10)],
                  Expanded(
                    child: ReliefText(
                      label,
                      style: theme.textTheme.body.copyWith(color: ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
                  if (chosen) theme.glyphs.build(context, RawGlyph.check),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
