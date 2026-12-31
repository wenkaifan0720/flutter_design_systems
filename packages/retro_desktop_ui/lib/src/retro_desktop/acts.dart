import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';

import 'component_themes.dart';
import 'controls.dart' show RetroDesktopIconButton, RetroDesktopPopupButton;
import 'parts/face.dart';
import 'press.dart';
import 'theme.dart';

import 'package:ui_core/ui_core.dart' show RawGlyph;

import 'glyphs.dart';
import 'parts/layout.dart'
    show
        RetroDesktopReach,
        retroDesktopButtonFill,
        retroDesktopHugs,
        retroDesktopOwnSize;
import 'parts/caps.dart';
import 'tokens.dart';
import 'parts/common.dart' show retroDesktopOutdent;
import 'parts/modal.dart';
import 'parts/actions.dart' show retroDesktopInActionBar;
import 'parts/marks.dart' show retroDesktopAlertArt;
import 'tone.dart';
import 'frames.dart' show retroDesktopActiveHere;
import 'parts/glyph.dart';
import 'parts/words.dart';

const _clear = Color(0x00000000);

/// How large a button is. The area that can be pressed is never below the least size.
enum RetroDesktopButtonSize {
  /// For a button inside another component.
  small,

  /// The usual size.
  medium,

  /// For the main button of a page.
  large,
}

/// A button. The main one of a page has [isDefaultAction], and [RetroDesktopButton.text] has no border.
///
/// It is as wide as its label; set [wide] for a button that fills a phone's width.
///
/// ```dart
/// RetroDesktopButton(Text('Save'), isDefaultAction: true, onPressed: () {})
/// ```
class RetroDesktopButton extends StatelessWidget {
  /// A grey button.
  const RetroDesktopButton(
    this.label, {
    super.key,
    this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
    this.size = RetroDesktopButtonSize.medium,
    this.wide = false,
    this.busy = false,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    this.icon,
    this.mark,
    this.iconOnPhone = false,
    this.style,
  }) : _text = false;

  /// A button without a border, for a minor action.
  ///
  /// While it is pressed or has the focus, its background goes 16 beyond its text, or 10 on a small one: leave that
  /// much space beside another button.
  const RetroDesktopButton.text(
    this.label, {
    super.key,
    this.onPressed,
    this.isDestructiveAction = false,
    this.size = RetroDesktopButtonSize.medium,
    this.wide = false,
    this.busy = false,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    this.icon,
    this.mark,
    this.style,
  }) : _text = true,
       isDefaultAction = false,
       iconOnPhone = false;

  /// The label.
  final Widget label;

  /// {@template retro_desktop.onPressed}
  /// Called when pressed; null disables it.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// Whether it is the main button of the window, the one that Enter presses. Use one in a window.
  final bool isDefaultAction;

  /// Whether it deletes something: a stop sign is before the label, unless you give an [icon] or a [mark].
  final bool isDestructiveAction;

  /// Its size.
  final RetroDesktopButtonSize size;

  /// Whether it fills the width in a window less than 600 wide. On a wider one it fills only a space of up to 320, and
  /// is otherwise as wide as its label.
  final bool wide;

  /// Whether the action is going on: it shows a loading mark and can't be pressed.
  final bool busy;

  /// Whether to show the loading mark; null follows [busy].
  final bool? showBusy;

  /// {@template retro_desktop.focusNode}
  /// The focus node; null creates one.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template retro_desktop.autofocus}
  /// Whether it takes the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  /// The icon beside the label.
  final Widget? icon;

  /// What is before the icon and the label, such as an avatar.
  final Widget? mark;

  /// Whether only the [icon] is shown in a window less than 1024 wide.
  final bool iconOnPhone;

  /// Its style, over the theme's for its kind: [RetroDesktopThemeData.buttonTheme],
  /// [RetroDesktopThemeData.defaultButtonTheme] or [RetroDesktopThemeData.textButtonTheme].
  ///
  /// Also uses `tapTargetSize`.
  final RetroDesktopStyle? style;

  final bool _text;

  @override
  Widget build(BuildContext context) {
    // A destructive button keeps the face it would have and carries the stop sign before its words; a default one is
    // the default face, as an alert's default "Erase" stood: no black slab, which reads as held or chosen (the state
    // law), and no red face, which the language never had.
    final mark =
        this.mark ??
        (isDestructiveAction && icon == null
            ? retroDesktopAlertArt(
                RetroDesktopTheme.of(context),
                RetroDesktopTone.danger,
                size: 16,
              )
            : null);
    // A label that is no plain text, such as a swap, is drawn as it is and says its own name.
    final words = retroDesktopPlainText(label);
    final other = words == null ? label : null;
    if (_text) {
      return _ExtraButton(
        words,
        onPressed: onPressed,
        icon: icon,
        mark: mark,
        size: size,
        wide: wide,
        busy: busy,
        showBusy: showBusy,
        focusNode: focusNode,
        autofocus: autofocus,
        isDefaultAction: !_text,
        style: style,
        child: other,
      );
    }
    if (isDefaultAction) {
      // Only the front window's default is Return's: in a window behind, or under an alert, it keeps its place and
      // its ring, quiet.
      return RetroDesktopModalWatch(
        builder: (context) => _DefaultButton(
          words,
          onPressed: onPressed,
          size: size,
          wide: wide,
          busy: busy,
          showBusy: showBusy,
          focusNode: focusNode,
          autofocus: autofocus,
          icon: icon,
          mark: mark,
          iconOnPhone: iconOnPhone,
          // Out of use it lays the highlight down, as it does in a window behind: a plain face in its grey ring,
          // its words half strength, the one look a button out of use has.
          quiet: !retroDesktopActiveHere(context) || onPressed == null,
          style: style,
          child: other,
        ),
      );
    }
    return _PlainButton(
      words,
      onPressed: onPressed,
      size: size,
      wide: wide,
      busy: busy,
      showBusy: showBusy,
      focusNode: focusNode,
      autofocus: autofocus,
      icon: icon,
      mark: mark,
      iconOnPhone: iconOnPhone,
      style: style,
      child: other,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        FlagProperty(
          'isDefaultAction',
          value: isDefaultAction,
          ifTrue: 'isDefaultAction',
        ),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      )
      ..add(
        EnumProperty<RetroDesktopButtonSize>(
          'size',
          size,
          defaultValue: RetroDesktopButtonSize.medium,
        ),
      )
      ..add(FlagProperty('wide', value: wide, ifTrue: 'wide'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(DiagnosticsProperty<bool>('showBusy', showBusy, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty('iconOnPhone', value: iconOnPhone, ifTrue: 'iconOnPhone'),
      )
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A button's words on its middle line: [label], or the widget the app gave in its place. Null, none to draw.
Widget? _words(String? label, Widget? child) => switch (label) {
  null => child == null ? null : RetroDesktopCaps(child),
  '' => null,
  _ => RetroDesktopCaps(Text(label, textAlign: TextAlign.center)),
};

// The default face: the highlight in a ringed frame.
class _DefaultButton extends StatelessWidget {
  const _DefaultButton(
    this.label, {
    this.child,
    this.onPressed,
    this.size = RetroDesktopButtonSize.medium,
    this.wide = false,
    this.busy = false,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    this.icon,
    this.mark,
    this.iconOnPhone = false,
    this.quiet = false,
    this.style,
  });

  /// The label; null shows [child].
  final String? label;

  /// The label as a widget.
  final Widget? child;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// Its size.
  final RetroDesktopButtonSize size;

  /// Whether it fills the width of a narrow window, and whether the action is going on.
  final bool wide, busy;

  /// Whether its window isn't the front one, so that it is grey.
  final bool quiet;

  /// Whether to show the loading mark; null follows [busy].
  final bool? showBusy;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// The icon beside the label.
  final Widget? icon;

  /// What is before the icon and the label.
  final Widget? mark;

  /// Whether only the [icon] is shown in a window less than 1024 wide.
  final bool iconOnPhone;

  /// {@template retro_desktop.style}
  /// Its style, over the theme's. What it doesn't set keeps the theme's value.
  /// {@endtemplate}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => wide
      ? retroDesktopButtonFill(child: _draw(context))
      // In a window's buttons the bar sizes the face: its own size in the row, the column's width when it stacks.
      : retroDesktopInActionBar(context)
      ? _draw(context)
      : retroDesktopOwnSize(child: _draw(context));
  Widget _draw(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final compact = size == RetroDesktopButtonSize.small;
    final alone = iconOnPhone && icon != null && !t.desk && label != null;
    final words = alone ? null : _words(label, child);
    final glyph = (showBusy ?? busy)
        ? const RetroDesktopGlyph(RawGlyph.busy)
        : icon;
    final leading = (showBusy ?? busy) ? null : mark;
    return RetroDesktopPressable(
      tapTargetSize:
          style?.tapTargetSize ??
          (quiet ? t.buttonTheme : t.defaultButtonTheme).tapTargetSize,
      onPressed: onPressed,
      label: label,
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states) => ConstrainedBox(
        constraints: BoxConstraints(
          // One line up to 300 on a desk; on a phone up to half the screen (the
          // old 200 broke a two-word label beside one-word buttons onto two
          // lines; more would starve a title written beside it), never under
          // 160, which a glyph, a word and the padding need. The room is for
          // words, so it grows with the reader's text: at twice the size the
          // same cap broke "Delete document" onto two lines in an empty row.
          maxWidth: wide
              ? double.infinity
              : MediaQuery.textScalerOf(context).scale(
                  t.desk
                      ? 300
                      : math.min(
                          300,
                          math.max(160, MediaQuery.widthOf(context) / 2),
                        ),
                ),
        ),
        child: retroDesktopSurface(
          states: states,
          style: style,
          scale: RetroDesktopSurfaceScale.button,
          defaultRing: true,
          // The ring is the button's outline: beside a plain button it shows
          // the same top and bottom.
          ringInBox: true,
          // In a window behind, the ring stands in the inactive grey round a plain face: the place and the size stay,
          // and the one default Return presses is the front window's.
          ringColor: quiet ? c.textTertiary : null,
          // The blue runs to the outline, which stands on the keyline: a grey
          // shade line inside it would read as the face stopping short.
          // Lit at the top start, in shade at the bottom end, in light and dark mode (the light law), so a press turns
          // the bevel in and does not only darken the face: mixed with the greys, both edges would stand paler than
          // the blue, and in dark mode both darker.
          bevelTint: quiet
              ? null
              : (
                  light: Color.lerp(
                    c.highlightSurfaceTop,
                    const Color(0xFFFFFFFF),
                    .5,
                  )!,
                  shade: c.highlightDark,
                ),
          flat: quiet ? null : c.highlight,
          gradient: quiet
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: states.contains(WidgetState.pressed)
                      ? [c.platinum, c.platinumDark]
                      : [c.platinumLight, c.platinum],
                )
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, .6, 1],
                  colors: states.contains(WidgetState.pressed)
                      ? [
                          c.highlightSurfaceBottom,
                          c.highlightSurfaceBottom,
                          c.highlightSurfaceMiddle,
                        ]
                      : [
                          c.highlightSurfaceTop,
                          c.highlightSurfaceMiddle,
                          c.highlightSurfaceBottom,
                        ],
                ),

          component: quiet
              ? t.buttonTheme.over(
                  RetroDesktopStyle(
                    foregroundColor: WidgetStatePropertyAll(c.text),
                    textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
                    iconSize: const WidgetStatePropertyAll(15),
                  ),
                )
              : t.defaultButtonTheme.over(
                  RetroDesktopStyle(
                    foregroundColor: WidgetStatePropertyAll(c.onHighlight),
                    textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
                    iconSize: const WidgetStatePropertyAll(15),
                  ),
                ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 17,
            vertical: compact
                ? 3
                : size == RetroDesktopButtonSize.large
                ? 11
                : 7,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null)
                ExcludeSemantics(child: leading)
              else if (glyph != null)
                retroDesktopGlyph(glyph),
              if ((leading != null || glyph != null) && words != null)
                const SizedBox(width: RetroDesktopSpacing.s6),
              if (words != null) Flexible(child: words),
            ],
          ),
        ),
      ),
    );
  }
}

// The plain face: grey, raised.
class _PlainButton extends StatelessWidget {
  const _PlainButton(
    this.label, {
    this.child,
    this.onPressed,
    this.size = RetroDesktopButtonSize.medium,
    this.wide = false,
    this.busy = false,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    this.icon,
    this.mark,
    this.iconOnPhone = false,
    this.style,
  });

  /// The label; null shows [child].
  final String? label;

  /// The label as a widget.
  final Widget? child;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// Its size.
  final RetroDesktopButtonSize size;

  /// Whether it fills the width of a narrow window, and whether the action is going on.
  final bool wide, busy;

  /// Whether to show the loading mark; null follows [busy].
  final bool? showBusy;

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// The icon beside the label.
  final Widget? icon;

  /// What is before the icon and the label.
  final Widget? mark;

  /// Whether only the [icon] is shown in a window less than 1024 wide.
  final bool iconOnPhone;

  /// {@macro retro_desktop.style}
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => wide
      ? retroDesktopButtonFill(child: _draw(context))
      // In a window's buttons the bar sizes the face: its own size in the row, the column's width when it stacks.
      : retroDesktopInActionBar(context)
      ? _draw(context)
      : retroDesktopOwnSize(child: _draw(context));
  Widget _draw(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final compact = size == RetroDesktopButtonSize.small;
    final alone = iconOnPhone && icon != null && !t.desk && label != null;
    final words = alone ? null : _words(label, child);
    final glyph = (showBusy ?? busy)
        ? const RetroDesktopGlyph(RawGlyph.busy)
        : icon;
    final leading = (showBusy ?? busy) ? null : mark;
    return RetroDesktopPressable(
      tapTargetSize: style?.tapTargetSize ?? t.buttonTheme.tapTargetSize,
      onPressed: onPressed,
      label: label,
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states) => ConstrainedBox(
        constraints: BoxConstraints(
          // A button keeps its words on one line up to 280 on a desk (at 600,
          // "Open the command palette" broke onto two lines at 168), and on a
          // phone up to half the screen ("Document commands" beside one-word
          // buttons fits; a title written beside a long one keeps its half).
          // The room grows with the reader's text, as a line button's does.
          maxWidth: wide
              ? double.infinity
              : MediaQuery.textScalerOf(context).scale(
                  t.desk || retroDesktopHugs(context)
                      ? 280
                      : math.min(
                          280,
                          math.max(160, MediaQuery.widthOf(context) / 2),
                        ),
                ),
        ),
        child: retroDesktopSurface(
          states: states,
          style: style,
          scale: RetroDesktopSurfaceScale.button,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: states.contains(WidgetState.pressed)
                ? [c.platinum, c.platinumDark]
                : [c.platinumLight, c.platinum],
          ),

          component: t.buttonTheme.over(
            RetroDesktopStyle(
              foregroundColor: WidgetStatePropertyAll(c.text),
              textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
              iconSize: const WidgetStatePropertyAll(15),
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 13,
            vertical: compact
                ? 3
                : size == RetroDesktopButtonSize.large
                ? 11
                : 7,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null)
                ExcludeSemantics(child: leading)
              else if (glyph != null)
                retroDesktopGlyph(glyph),
              if ((leading != null || glyph != null) && words != null)
                const SizedBox(width: RetroDesktopSpacing.s6),
              if (words != null) Flexible(child: words),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExtraButton extends StatelessWidget {
  const _ExtraButton(
    this.label, {
    this.child,
    this.onPressed,
    this.icon,
    this.mark,
    required this.size,
    required this.wide,
    required this.busy,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    this.isDefaultAction = false,
    this.style,
  });
  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Widget? mark;
  final RetroDesktopButtonSize size;
  final bool wide, busy, isDefaultAction;
  final bool? showBusy;
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final glyph = icon;
    final face = RetroDesktopPressable(
      tapTargetSize:
          style?.tapTargetSize ??
          (isDefaultAction ? t.defaultButtonTheme : t.textButtonTheme)
              .tapTargetSize,
      label: label,
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      builder: (context, states) {
        final bevel =
            isDefaultAction ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.pressed);
        final inset = bevel ? 0.0 : t.strokes.hairline;
        return retroDesktopSurface(
          states: states,
          bevel: bevel,
          scale: RetroDesktopSurfaceScale.button,
          flat: isDefaultAction ? t.colors.text : null,
          component: isDefaultAction
              ? t.defaultButtonTheme.over(
                  RetroDesktopStyle(
                    backgroundColor: WidgetStatePropertyAll(t.colors.text),
                    foregroundColor: WidgetStatePropertyAll(t.colors.paper),
                    textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
                    iconSize: const WidgetStatePropertyAll(15),
                  ),
                )
              // No surface at rest on any ground: a window-coloured fill stood as a grey slab on a lighter card. Held
              // or focused, the window's face.
              : t.textButtonTheme.over(
                  RetroDesktopStyle(
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => bevel ? t.colors.platinum : _clear,
                    ),
                    textStyle: WidgetStatePropertyAll(t.textTheme.chrome),
                    iconSize: const WidgetStatePropertyAll(15),
                    side: WidgetStateProperty.resolveWith(
                      (states) => BorderSide(
                        color: states.contains(WidgetState.focused)
                            ? t.colors.control
                            : bevel
                            ? t.colors.platinum
                            : _clear,
                      ),
                    ),
                  ),
                ),
          style: style,
          padding: EdgeInsets.symmetric(
            horizontal:
                (size == RetroDesktopButtonSize.small ? 10 : 16) +
                inset / t.density.horizontal,
            vertical:
                (size == RetroDesktopButtonSize.large
                    ? 11
                    : size == RetroDesktopButtonSize.small
                    ? 3
                    : 7) +
                inset / t.density.vertical,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showBusy ?? busy)
                const Text('…')
              else if (mark != null)
                ExcludeSemantics(child: mark!)
              else if (glyph != null)
                retroDesktopGlyph(glyph),
              if (glyph != null || mark != null || (showBusy ?? busy))
                const SizedBox(width: RetroDesktopSpacing.s6),
              if (_words(label, child) case final words?)
                Flexible(child: words),
            ],
          ),
        );
      },
    );
    // A quiet button shows no surface at rest: its glyph or words stand on its
    // column's edge, and the face it shows held or focused stands out past
    // the edge by its padding and rim.
    final placed = isDefaultAction || wide
        ? face
        : retroDesktopOutdent(
            start:
                (size == RetroDesktopButtonSize.small ? 10 : 16) *
                    t.density.horizontal +
                retroDesktopEdgeWidth(t),
            child: face,
          );
    // It keeps to its words in a column that stretches it, at every width: on
    // a phone, spanning the column floated its words in the middle of
    // nothing. A press anywhere in its row still reaches it.
    return retroDesktopButtonFill(child: placed, always: !wide);
  }
}

/// A link, alone or in a sentence.
///
/// ```dart
/// RetroDesktopLink(Text('Read more'), onPressed: () {})
/// ```
class RetroDesktopLink extends StatelessWidget {
  /// A link that says [label].
  const RetroDesktopLink(
    this.label, {
    super.key,
    this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.inSentence = false,
    this.busy = false,
  });

  /// {@macro retro_desktop.focusNode}
  final FocusNode? focusNode;

  /// {@macro retro_desktop.autofocus}
  final bool autofocus;

  /// Whether it is in a sentence, and takes the size of the text around it.
  final bool inSentence;

  /// Whether the action is going on: it can't be pressed.
  final bool busy;

  /// The text.
  final Widget label;

  /// {@macro retro_desktop.onPressed}
  final VoidCallback? onPressed;

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `foregroundColor`, `textStyle` and `tapTargetSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
    final onDesk = !identical(t, RetroDesktopTheme.of(context));
    // Set in a paragraph (a WidgetSpan), it is a run of its words: the paragraph scales it with the reader's text size,
    // and it stands no taller than the line, where a target of its own would open a gap.
    final inLine =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RetroDesktopPressable(
      tapTargetSize:
          style?.tapTargetSize ??
          (inLine ? Size.zero : t.textButtonTheme.tapTargetSize),
      label: retroDesktopPlainText(label),
      focusNode: focusNode,
      autofocus: autofocus,
      busy: busy,
      onPressed: onPressed,
      button: false,
      link: true,
      builder: (context, states) => RetroDesktopSlotText(
        label,
        style:
            (RetroDesktopStyle.first(
                      [style, t.textButtonTheme],
                      (s) => s.textStyle,
                      states,
                    ) ??
                    (inSentence
                        ? DefaultTextStyle.of(context).style
                        : t.textTheme.body))
                .copyWith(
                  color:
                      RetroDesktopStyle.first(
                        [style, t.textButtonTheme],
                        (s) => s.foregroundColor,
                        states,
                      ) ??
                      // Held, a link takes the deeper ink a pressed link
                      // took on the period's desktops.
                      // Straight on the desk, whose colour the highlight is
                      // near, it is told by its line.
                      (onDesk
                          ? t.colors.text
                          : states.contains(WidgetState.pressed)
                          ? t.colors.highlightDark
                          : t.colors.highlight),
                  decoration: TextDecoration.underline,
                ),
      ),
    );
    return inLine ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('inSentence', value: inSentence, ifTrue: 'inSentence'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(StringProperty('label', retroDesktopPlainText(label)))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// Where the text of a text field starts, from the inside of its border. Not
/// exported.
double retroDesktopFieldStart(RetroDesktopThemeData theme) => theme.density
    .apply(
      const EdgeInsets.only(left: RetroDesktopSpacing.s8),
      TextDirection.ltr,
    )
    .left;

/// The space after [child] at the end of a field that is [high] inside its
/// border: the same as above it, when it is a button with a surface of its own.
/// Null for any other widget. Not exported.
double? retroDesktopFieldEnd(BuildContext context, Widget? child, double high) {
  final (small, square) = switch (child) {
    RetroDesktopButton(_text: false, :final size) => (
      size == RetroDesktopButtonSize.small,
      false,
    ),
    RetroDesktopIconButton(:final size) => (
      size == RetroDesktopButtonSize.small,
      true,
    ),
    RetroDesktopPopupButton() => (false, false),
    _ => (null, false),
  };
  if (small == null) return null;
  final face = small
      ? retroDesktopSmallButtonSurfaceHeight(context)
      : retroDesktopButtonSurfaceHeight(context);
  // The area that can be pressed is wider than a square button and has a part
  // of the space.
  final wide = square
      ? math.max(face, RetroDesktopReach.minimumSize(context).width)
      : face;
  return math.max(0, (high - wide) / 2);
}
