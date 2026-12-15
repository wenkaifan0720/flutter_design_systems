// Comic's floating action button, button group, toggle group and split button on ui_core's behaviour, and a
// keyboard key. Each is built from Comic's own parts: the button's surface, the segmented control's track, the
// menu's panel.
import 'package:flutter/foundation.dart';

import 'component_themes.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/track.dart';

import 'press.dart';
import 'raised.dart';
import 'styled.dart';
import 'theme.dart';
import 'parts/cap_label.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'parts/menu_rows.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';
import 'parts/glyph.dart';

/// One action in a [ComicButtonGroup].
@immutable
class ComicButtonGroupItem {
  /// Creates a [ComicButtonGroupItem].
  const ComicButtonGroupItem(
    this.label, {
    this.labelWidget,
    this.icon,
    this.onPressed,
    this.iconOnly = false,
    this.selected,
  });

  /// The label as a widget, drawn in its place: a [Text] is lettered as the string is; any other widget is laid out as given. The string stays what a screen reader, type-ahead and search read.
  final Widget? labelWidget;

  /// Its text, and its name for a screen reader.
  final String label;

  /// An optional glyph before the text.
  final Widget? icon;

  /// Called when pressed; null disables this one.
  final VoidCallback? onPressed;

  /// Shows the glyph alone (give it an [icon]).
  final bool iconOnly;

  /// Whether the action stays on (bold, italic): on (true) it takes the
  /// toggle group's chosen fill and a screen reader hears it selected; off
  /// (false) it stands plain. Null: a plain action.
  final bool? selected;
}

/// Related actions joined in one trough, the segmented control's: each its own press, its tint and ring concentric
/// with the trough. Each takes its own width. An action can stay on ([ComicButtonGroupItem.selected]), as a toolbar's
/// bold does; for one choice of several, a [ComicToggleGroup].
///
/// It is a toolbar: one Tab stop, Tab entering on the action last used, else the first, and the next Tab leaving.
/// Left and Right move between the actions, round the ends, mirrored right to left; Home and End go to the first and
/// the last; actions that are off are passed over. A screen reader hears one toolbar named by [semanticLabel].
///
/// ```dart
/// ComicButtonGroup(semanticLabel: 'Text', items: [ComicButtonGroupItem('Copy', onPressed: copy), ComicButtonGroupItem('Paste', onPressed: paste)])
/// ```
class ComicButtonGroup extends StatelessWidget {
  /// Creates a [ComicButtonGroup].
  const ComicButtonGroup({
    super.key,
    this.style,
    required this.items,
    this.semanticLabel,
  });

  /// This button group's style, over [ComicComponentThemes.segmentedButtonStyle]: fill (the track), side or edge (its border), and for each item its surface.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// The actions, in reading order.
  final List<ComicButtonGroupItem> items;

  /// What the group is, for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      {
        if (items.isNotEmpty && items.every((item) => item.onPressed == null))
          WidgetState.disabled,
      },
    );
    final rim = comicBorderSide(t, look, c.nightLine);
    final outer = comicPartShape(t, look, RawCorner.extraSmall);
    final inner = ComicTrack.cellShape(outer, rim);
    return comicSized(
      look,
      RawToolbar(
        semanticLabel: semanticLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ComicTrack(
            shape: outer,
            side: rim,
            fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
            equal: false,
            cells: [
              for (final item in items)
                ComicPressable(
                  look: look,
                  semanticLabel: item.label,
                  onPressed: item.onPressed,
                  selected: item.selected,
                  tint: false,
                  ring: false,
                  sink: false,
                  builder: (context, states) {
                    // On: the toggle group's chosen fill.
                    final on = item.selected ?? false;
                    final lit = comicStyleOf(
                      [style, t.components.segmentedButtonStyle],
                      const {WidgetState.selected},
                    );
                    return ComicTrackCell(
                      states: states.difference({WidgetState.selected}),
                      shape: inner,
                      side: comicDisabledRowSide(t, look.at(states)),
                      fill: on ? (lit.backgroundColor ?? c.caption) : null,
                      child: _words(
                        context,
                        t,
                        item.label,
                        item.icon,
                        item.iconOnly,
                        on ? c.onCaption : (c.dark ? c.text : c.onPaper),
                        shown: item.labelWidget,
                        textStyle: look.textStyle,
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<ComicButtonGroupItem>('items', items))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

Widget _words(
  BuildContext context,
  ComicThemeData t,
  String label,
  Widget? icon,
  bool iconOnly,
  Color ink, {
  Widget? shown,
  TextStyle? textStyle,
}) {
  final text = comicDisplayFor(
    label,
    t.type.button,
    locale: Localizations.maybeLocaleOf(context),
  ).merge(textStyle).copyWith(color: ink);
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ComicGlyphBox(icon, size: 18, color: ink),
      if (icon != null && !iconOnly) const SizedBox(width: ComicSpace.close),
      if (!iconOnly || icon == null)
        ComicCapLabel(
          child: comicText(
            shown ?? Text(label),
            text,
            maxLines: 1,
            softWrap: false,
          ),
        ),
    ],
  );
}

/// A group of toggle buttons with a shared selection track.
/// Set [multiSelectionEnabled] to allow several selections. Arrow keys move focus within
/// the group. Space and Enter toggle the focused button.
///
/// ```dart
/// ComicToggleGroup<String>(semanticLabel: 'Style', values: const ['Bold', 'Italic'], selected: on, multiSelectionEnabled: true, labelOf: (v) => v, onSelectionChanged: (next) => setState(() => on = next))
/// ```
class ComicToggleGroup<T> extends StatelessWidget {
  /// Creates a [ComicToggleGroup].
  const ComicToggleGroup({
    this.labelBuilder,
    super.key,
    this.style,
    required this.values,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.iconOf,
    this.iconOnly = false,
    this.multiSelectionEnabled = false,
    this.emptySelectionAllowed = false,
    this.isEnabled,
    this.semanticLabel,
  });

  /// This toggle group's style, over [ComicComponentThemes.segmentedButtonStyle]: fill (the track), side or edge (its border), and for each item its surface.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// Draws a button's words as a widget in place of [labelOf]'s string, which stays what a screen reader reads.
  final Widget Function(BuildContext context, T value)? labelBuilder;

  /// Every value, in reading order.
  final List<T> values;

  /// The values that are on.
  final Set<T> selected;

  /// Called with the next set; null disables the group.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// A value's words, and its name for a screen reader.
  final String Function(T value) labelOf;

  /// A value's glyph, if it has one.
  final Widget? Function(T value)? iconOf;

  /// Shows each glyph alone (give every value an icon).
  final bool iconOnly;

  /// Any number can be on; otherwise one at a time.
  final bool multiSelectionEnabled;

  /// The last one can be turned off.
  final bool emptySelectionAllowed;

  /// Whether a value can be pressed; null: all.
  final bool Function(T value)? isEnabled;

  /// What the group is, for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      {if (onSelectionChanged == null) WidgetState.disabled},
    );
    final rim = comicBorderSide(t, look, c.nightLine);
    final outer = comicPartShape(t, look, RawCorner.extraSmall);
    final inner = ComicTrack.cellShape(outer, rim);
    final lit = comicStyleOf(
      [style, t.components.segmentedButtonStyle],
      const {WidgetState.selected},
    );
    return comicSized(
      look,
      RawSegmentedButton<T>(
        options: values,
        selected: selected,
        onSelectionChanged: onSelectionChanged,
        multiSelectionEnabled: multiSelectionEnabled,
        emptySelectionAllowed: emptySelectionAllowed,
        isEnabled: isEnabled,
        labelOf: labelOf,
        semanticLabel: semanticLabel,
        // The trough sizes each cell (a field's height, its words' width) and the face fills it: ui_core's own least
        // size would centre the face loose in the cell, its chosen fill a marker behind the word.
        minimumSize: Size.zero,
        layoutBuilder: (context, items) => Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ComicTrack(
            shape: outer,
            side: rim,
            fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
            cells: items,
          ),
        ),
        itemBuilder: (context, value, states) {
          final on = states.contains(WidgetState.selected);
          final ink = on ? c.onCaption : (c.dark ? c.text : c.onPaper);
          final face = ComicTrackCell(
            states: states.difference({WidgetState.selected}),
            shape: inner,
            side: comicDisabledRowSide(t, look.at(states)),
            fill: on ? (lit.backgroundColor ?? c.caption) : null,
            child: _words(
              context,
              t,
              labelOf(value),
              iconOf?.call(value),
              iconOnly,
              ink,
              shown: labelBuilder?.call(context, value),
              textStyle: look.textStyle,
            ),
          );
          return ComicScreened(
            on: states.contains(WidgetState.disabled),
            child: face,
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<T>('values', values))
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<String Function(T value)>.has('labelOf', labelOf),
      )
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'labelBuilder',
          labelBuilder,
        ),
      )
      ..add(ObjectFlagProperty<Widget? Function(T value)>.has('iconOf', iconOf))
      ..add(
        FlagProperty(
          'iconOnly',
          value: iconOnly,
          ifTrue: 'iconOnly',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'emptySelectionAllowed',
          value: emptySelectionAllowed,
          ifTrue: 'allowEmpty',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T value)>.has('isEnabled', isEnabled),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// One more action behind a [ComicSplitButton]'s arrow.
@immutable
class ComicSplitAction {
  /// Creates a [ComicSplitAction].
  const ComicSplitAction(
    this.label, {
    required this.onPressed,
    this.labelWidget,
    this.leading,
  });

  /// Its text: what a screen reader and type-ahead read, and what the menu shows unless [labelWidget] is given.
  final String label;

  /// What the menu shows in place of [label]'s words; null: [label].
  final Widget? labelWidget;

  /// A glyph before the text; null: none.
  final Widget? leading;

  /// Called when chosen; null disables it.
  final VoidCallback? onPressed;
}

/// A primary action and a menu button in one frame.
/// The label runs the primary action. The arrow opens [actions] and regains
/// focus when the menu closes.
///
/// ```dart
/// ComicSplitButton(Text('Save'), onPressed: save, actions: [ComicSplitAction('Save as copy', onPressed: copy)])
/// ```
class ComicSplitButton extends StatelessWidget {
  /// Creates a [ComicSplitButton].
  const ComicSplitButton(
    this.label, {
    super.key,
    this.style,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
  });

  /// This split button's style, over [ComicComponentThemes.splitButtonStyle]: as a filled button reads it, over the filled button style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// The main action's words.
  final Widget label;

  /// The main action; null disables that half.
  final VoidCallback? onPressed;

  /// What the arrow offers. With none to take, the arrow is disabled.
  final List<ComicSplitAction> actions;

  /// The arrow's name for a screen reader; null takes `RawWidgetsLocalizations.splitButtonMenuLabel`.
  final String? menuLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf(
      [style, t.components.splitButtonStyle, t.components.filledButtonStyle],
      {if (onPressed == null) WidgetState.disabled},
    );
    final outer = comicPartShape(t, look, RawCorner.small);
    final rim = comicFilledBorderSide(t, look, c.nightLine);
    final inner = comicInsetShape(outer, rim.width + 3);
    final side = t.density.height(48);
    // Taller as its words grow with the reader's text size, as an act is.
    final height = RawControlBox.grownHeight(context, side, t.type.body);
    return comicSized(
      look,
      RawSplitButton(
        label: (comicTextOf(label) ?? ''),
        onPressed: onPressed,
        menuLabel:
            menuLabel ??
            RawWidgetsLocalizations.of(context).splitButtonMenuLabel,
        actions: [
          if (actions.any((a) => a.onPressed != null))
            for (final a in actions)
              RawSplitAction(
                label: a.label,
                labelWidget: a.labelWidget,
                leading: a.leading,
                onPressed: a.onPressed,
              ),
        ],
        // The act's two halves stand on one print (law 4), as the act does.
        layoutBuilder: (context, main, toggle) => ComicPlated(
          down: false,
          shape: outer,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? c.primary,
              shape: outer.copyWith(side: rim),
            ),
            child: IntrinsicHeight(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: main),
                  Container(width: rim.width, color: rim.color),
                  toggle,
                ],
              ),
            ),
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, :isOpen) = details;
          final ink = look.foregroundColor ?? c.onPrimary;
          final face = ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(height, comicTargetOf(context)),
              minWidth: math.max(side - 4, comicTargetOf(context)),
            ),
            child: Padding(
              padding: EdgeInsets.all(rim.width + 3),
              child: ComicHighlight(
                states: states,
                shape: inner,
                tintColor: ink,
                // A half pops on the act face, where its words were written.
                ringGap: look.backgroundColor ?? c.primary,
                child: Padding(
                  padding:
                      look.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: part == RawSplitPart.main ? 13 : 6,
                      ),
                  child: Center(
                    widthFactor: 1,
                    child: part == RawSplitPart.main
                        ? ComicCapLabel(
                            child: comicText(
                              label,
                              t.type.button
                                  .merge(look.textStyle)
                                  .copyWith(color: ink),
                              // A second line where one can't hold them, as
                              // an act's words take.
                              textAlign: TextAlign.center,
                              maxLines: 2,
                            ),
                          )
                        : ComicGlyph(
                            isOpen ? RawGlyph.collapse : RawGlyph.expand,
                            size: 20,
                            color: ink,
                          ),
                  ),
                ),
              ),
            ),
          );
          return ComicScreened(
            on: states.contains(WidgetState.disabled),
            child: face,
          );
        },
        itemBuilder: (context, action, states) => comicMenuRow(
          states,
          (states) => ComicMenuRowBox(
            states: states,
            label: action.labelWidget ?? Text(action.label),
            icon: action.leading,
          ),
        ),
        surfaceBuilder: (context, info, items) =>
            comicRaisedSurface(context, info.animation, info.maxSize, items),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(IterableProperty<ComicSplitAction>('actions', actions))
      ..add(StringProperty('menuLabel', menuLabel, defaultValue: null));
  }
}

/// The menu's raised part around ui_core's rows, fading in on [presence] and scrolling past [maxSize].
Widget comicRaisedSurface(
  BuildContext context,
  Animation<double> presence,
  Size maxSize,
  List<Widget> items, {
  double width = 320,
}) => AnimatedBuilder(
  // Drawn, not faded (law 6): the panel pops in from .92 at full ink and is gone the moment it has closed.
  animation: presence,
  builder: (context, child) => presence.isDismissed
      ? const SizedBox.shrink()
      : Transform.scale(
          scale: .92 + .08 * Curves.easeOutBack.transform(presence.value),
          alignment: Alignment.topCenter,
          child: child,
        ),
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: maxSize.height,
      maxWidth: math.min(width, maxSize.width),
    ),
    child: ComicRaisedFrame(
      child: SingleChildScrollView(
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    ),
  ),
);

/// A key on the keyboard, or a run of them, as a small cap standing on its own edge: Ctrl, K, Enter. Words beside it
/// say what it does; a screen reader hears the keys joined by "plus". [ComicKbd.shortcut] takes its keys from a
/// shortcut, as the platform orders them and the reader's language names them.
///
/// ```dart
/// ComicKbd(const ['Ctrl', 'K'])
/// ```
class ComicKbd extends StatelessWidget {
  /// Creates a [ComicKbd] for [keys], pressed together.
  const ComicKbd(this.keys, {super.key, this.style}) : shortcut = null;

  /// This part's style, over [ComicComponentThemes.tagStyle]: fill (the key), side or edge (its border), text style and foreground (its text).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// Creates a [ComicKbd] for the keys of [shortcut]: ui_core's `rawShortcutKeys`, spelled in words on every
  /// platform (Ctrl, Shift, Command, Enter), as Comic's surfaces draw none of Apple's ⌃ ⌥ ⇧ ⌘ ↵.
  const ComicKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    super.key,
    this.style,
  }) : keys = const [];

  /// The keys, in the order they're held; empty for [ComicKbd.shortcut], whose keys come from [shortcut].
  final List<String> keys;

  /// The shortcut the keys come from, for [ComicKbd.shortcut]; null for [keys] as given.
  final MenuSerializableShortcut? shortcut;

  /// [shortcut] as a menu row writes it ("Ctrl+N" here, "Command+N" on a Mac), for a menu entry's or a command's
  /// `shortcut`: ui_core's `rawShortcutLabel`, in the text [ComicKbd.shortcut] uses.
  ///
  /// ```dart
  /// RawMenuEntry(label: 'New', shortcut: ComicKbd.labelOf(context, const SingleActivator(LogicalKeyboardKey.keyN, control: true)))
  /// ```
  static String labelOf(
    BuildContext context,
    MenuSerializableShortcut shortcut,
  ) => _enterInWords(
    context,
    rawShortcutLabel(context, shortcut, appleSymbols: false),
  );

  // Off Apple's platforms ui_core writes Enter as ↵ even with its symbols off; Comic's faces draw no ↵, so Enter is
  // the reader's word there too, as it is on a Mac.
  static String _enterInWords(BuildContext context, String keys) => keys
      .replaceAll('↵', RawWidgetsLocalizations.of(context).keyboardKeyEnter);

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.tagStyle], const {});
    final keys = switch (shortcut) {
      null => this.keys,
      final shortcut => [
        for (final key in rawShortcutKeys(
          context,
          shortcut,
          appleSymbols: false,
        ))
          _enterInWords(context, key),
      ],
    };
    final words = comicTextStyle(
      t.type.text(13, 1.1, weight: FontWeight.w700, color: c.text),
      look,
    );
    // The cap stands on its edge: the same shape in the line's colour, two pixels taller, drawn under it (the look draws
    // no shadow). The line is the night issue's cream at night, as a field's contour is, so a cap reads on the black
    // ground.
    Widget cap(String key) => DecoratedBox(
      decoration: ShapeDecoration(
        color: c.nightLine,
        shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: ComicSpace.fine),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: look.backgroundColor ?? c.card,
            // The contour every part is drawn with: a 1.5 cap would read thinner than its neighbours.
            shape: comicShapeOr(look, t.shapes.small, t, RawCorner.small)
                .copyWith(
                  side:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.nightLine,
                        width: t.borderWidth(2),
                      ),
                ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: ComicSpace.close,
                    vertical: ComicSpace.nib,
                  ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ComicCapLabel(
                  child: Text(key, maxLines: 1, softWrap: false, style: words),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return comicSized(
      look,
      Semantics(
        label: keys.join(' plus '),
        excludeSemantics: true,
        // A shortcut keeps the order its keys are held in a right-to-left app too: Ctrl + K, never K + Ctrl.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < keys.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ComicSpace.tight,
                    ),
                    // In ink, as the caps' letters are.
                    child: Text('+', style: words),
                  ),
                cap(keys[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      );
  }
}
