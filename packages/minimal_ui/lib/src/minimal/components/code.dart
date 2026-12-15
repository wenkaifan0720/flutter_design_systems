import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/edge_fade.dart';
import '../glyphs.dart';
import '../helpers/controls.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'toast.dart';

/// The code register's measure: the block's line height, and the key
/// cap's height, padding and type.
abstract final class _CodeMetrics {
  static const double lineHeight = 18;
  static const double kbdHeight = 20;
  static const double kbdPad = 5;
  static const double kbdType = 11;
}

/// A block of code, a command or a token in mono on the sunken well — an
/// API key to paste, a webhook payload, a CLI line — with an optional
/// caption band ([label], usually the language or the file) and a copy
/// action that puts [code] on the clipboard and confirms with a toast.
///
/// Long lines scroll sideways rather than wrapping (`wrap: true` wraps
/// them); [lineNumbers] adds a faint number column, each number beside the
/// first line of its own line of code however that line wraps. Pass [onCopy] to
/// learn that it was copied; `copyable: false` drops the action.
///
/// ```dart
/// MinimalCodeBlock('curl -X POST https://api.example.com/v1/orders', label: 'bash')
/// ```
class MinimalCodeBlock extends StatelessWidget {
  /// A block showing [code].
  const MinimalCodeBlock(
    this.code, {
    super.key,
    this.label,
    this.copyable = true,
    this.onCopy,
    this.copiedMessage,
    this.wrap = false,
    this.lineNumbers = false,
    this.style,
  });

  /// The code, as it prints.
  final String code;

  /// The caption band's text: the language, a file name.
  final String? label;

  /// Whether it offers a copy action.
  final bool copyable;

  /// Called after [code] reaches the clipboard.
  final VoidCallback? onCopy;

  /// The toast the copy confirms with.
  final String? copiedMessage;

  /// Wrap long lines instead of scrolling them sideways.
  final bool wrap;

  /// Whether it numbers its lines.
  final bool lineNumbers;

  /// The block's style, over `components.codeBlock`: `fill` the well (the
  /// sunken fill unless given), `side` (or `edge`) its border, `shape`,
  /// `borderRadius` and `corners` its outline, `shadows` and `depth` a
  /// lift, `padding` the code's space (12 round it unless given; a copy
  /// action keeps its corner clear), `minimumSize`, `maximumSize` and
  /// `fixedSize` the well's size, `foreground` and `textStyle` the code's
  /// colour and text style (the mono grid keeps its line height unless given), and
  /// `iconColor` and `iconSize` the copy glyph.
  final MinimalStyle? style;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    showMinimalSnackBar(
      context,
      copiedMessage ?? MinimalLocalizations.of(context).copied,
      icon: const MinimalGlyph(RawGlyph.check),
    );
    onCopy?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([this.style, t.components.codeBlock], const {});
    // Code keeps the mono grid: a space is a full cell here, so
    // indentation lines up (the running-text mono's narrower word gap is
    // for dates and stamps).
    final grid = t.mono.copyWith(
      height: _CodeMetrics.lineHeight / t.mono.fontSize!,
      wordSpacing: 0,
    );
    final layered = so.textStyle;
    final style = (layered == null ? grid : grid.merge(layered)).copyWith(
      color: so.foregroundColor,
    );
    final room = so.paddingIn(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final lines = code.split('\n');
    final label = this.label;
    // One line of code's height at the text scale.
    final lineBox =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

    Widget text = Text(code, style: style, softWrap: wrap);
    if (lineNumbers) {
      final numberStyle = style.c(t.textTertiary);
      // As wide as the longest number at this text scale.
      final painter = TextPainter(
        text: TextSpan(
          text: '9' * lines.length.toString().length,
          style: numberStyle,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final column = painter.width.ceilToDouble() + MinimalSpacing.s4;
      painter.dispose();
      Widget number(String n) => ExcludeSemantics(
        child: SizedBox(
          width: column,
          child: Text(
            n,
            style: numberStyle,
            textAlign: TextAlign.end,
            softWrap: false,
          ),
        ),
      );
      const gap = SizedBox.square(dimension: MinimalSpacing.s12);
      text = wrap
          // Wrapped, each line is its own row, so a number stays beside
          // the line it counts.
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, line) in lines.indexed)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      number('${i + 1}'),
                      gap,
                      Expanded(child: Text(line, style: style)),
                    ],
                  ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                number(
                  [for (var i = 1; i <= lines.length; i++) '$i'].join('\n'),
                ),
                gap,
                text,
              ],
            );
    }
    // Leave the copy action's corner clear when it floats over line 1.
    final clearCorner = label == null && copyable;
    final side = room == null
        ? MinimalSpacing.s12
        : (rtl ? room.right : room.left);
    final sideEnd = room == null
        ? MinimalSpacing.s12
        : (rtl ? room.left : room.right);
    final top =
        room?.top ?? (label == null ? MinimalSpacing.s12 : MinimalSpacing.s8);
    final bottom = room?.bottom ?? MinimalSpacing.s12;
    // A scrolling line runs to the well's own edge and fades there, so a
    // line longer than the block reads as going on; its air at each end
    // scrolls with it.
    final scrollAir = EdgeInsetsDirectional.only(
      start: side,
      end: clearCorner ? 0 : sideEnd,
    ).resolve(Directionality.of(context));
    final body = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        wrap ? side : 0,
        top,
        clearCorner ? MinimalSpacing.s40 : (wrap ? sideEnd : 0),
        bottom,
      ),
      // Code reads left to right in every language; the frame around it
      // (the copy action's corner) still follows the page.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: wrap
            ? text
            : MinimalEdgeFade(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: scrollAir,
                  child: text,
                ),
              ),
      ),
    );
    // On the end keyline: its target grows toward the start and down.
    final copy = copyable
        ? MinimalTapAlignment(
            alignment: AlignmentDirectional.centerEnd,
            child: MinimalIconButton(
              Icon(LucideIcons.copy, size: so.iconSize, color: so.iconColor),
              semanticLabel: MinimalLocalizations.of(context).copy,
              size: MinimalButtonSize.small,
              variant: MinimalIconButtonVariant.ghost,
              onPressed: () => _copy(context),
            ),
          )
        : null;

    final well = Container(
      width: double.infinity,
      constraints: so.boxConstraints(),
      decoration: minimalFrame(
        so.outlineOr(t, RawCorner.small, t.shapes.small),
        fill: so.backgroundColor ?? t.sunken,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
        shadows: so.lift(t, null),
      ),
      child: label != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: MinimalSpacing.s12,
                    end: MinimalSpacing.s4,
                    top: MinimalSpacing.s4,
                  ),
                  // As tall as the copy button's target: 28 at a
                  // pointer, a finger's 40 at a finger.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: MinimalChromeMetrics.controlSm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            upperCaseFor(
                              label,
                              Localizations.maybeLocaleOf(context),
                            ),
                            semanticsLabel: label,
                            style: t.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ?copy,
                      ],
                    ),
                  ),
                ),
                body,
              ],
            )
          // The body spans the well, as under a caption band: a short
          // line starts at the left in every language rather than
          // hugging the start edge.
          : body,
    );
    return Semantics(
      container: true,
      label: MinimalLocalizations.of(context).code(label),
      child: label != null || copy == null
          ? well
          // The copy action stands on the first line's middle, as it stands
          // on the caption band's. It floats over the whole block, rim and
          // all: inside the rim a finger's target stood a pixel past the
          // well's box, where no tap reaches. Never so high that its target
          // stands past the block's top.
          : Stack(
              fit: StackFit.passthrough,
              children: [
                well,
                PositionedDirectional(
                  top: math.max(
                    t.hairline + top + lineBox / 2,
                    minimalTapTargetHeight(context) / 2,
                  ),
                  end: t.hairline + MinimalSpacing.s4,
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5),
                    child: copy,
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('code', code))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        FlagProperty('copyable', value: copyable, ifFalse: 'copyable: false'),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onCopy', onCopy))
      ..add(StringProperty('copiedMessage', copiedMessage, defaultValue: null))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wrap'))
      ..add(
        FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'lineNumbers'),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An inline key cap — `⌘`, `K`, `Esc` — the shortcut a menu row or a
/// command palette prints beside an action: a small mono label on the
/// quiet fill in a flat hairline box, as every Minimal edge is.
/// [MinimalKbd.chord] prints a whole chord (`'⌘ K'`) as caps side by side,
/// left to right in every language, as a code reads, and announced as one
/// shortcut. The modifier symbols (`⌘ ⇧ ⌥ ⌃`), which the
/// mono typeface does not carry, are drawn as glyphs — so a component that
/// prints a shortcut prints caps, never the symbols as text.
///
/// ```dart
/// MinimalKbd.chord('⌘ K')
/// ```
class MinimalKbd extends StatelessWidget {
  /// A key cap saying [keyLabel].
  const MinimalKbd(this.keyLabel, {super.key, this.style});

  /// A chord of space-separated keys (`'⌘ ⇧ P'`) as caps side by side,
  /// announced once as `Shortcut Command Shift P`; [style] dresses each cap.
  static Widget chord(String keys, {Key? key, MinimalStyle? style}) =>
      _Chord(keys, key: key, style: style);

  /// A keyboard shortcut's keys as caps side by side, in the platform's
  /// order and the reader's words, as Flutter's own menus print them
  /// (ui_core's [rawShortcutKeys]: `⇧ ⌘ N` on a Mac, `Ctrl Shift N`
  /// elsewhere), announced once in words (`Shortcut Shift+Command+N`).
  ///
  /// ```dart
  /// MinimalKbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyK, meta: true))
  /// ```
  static Widget shortcut(
    MenuSerializableShortcut keys, {
    Key? key,
    MinimalStyle? style,
  }) => _Shortcut(keys, key: key, style: style);

  /// What the cap prints.
  final String keyLabel;

  /// The cap's style, over `components.kbd`: `fill` its surface (the quiet fill
  /// unless given), `side` (or `edge`) its border, `shape`, `borderRadius`
  /// and `corners` its outline, `shadows` and `depth` a lift, `padding`
  /// its space, `minimumSize`, `maximumSize` and `fixedSize` its size (a
  /// 20 px square at least unless given), `foreground` and `textStyle` the
  /// key's colour and text style, and `iconColor` and `iconSize` a modifier's glyph.
  final MinimalStyle? style;

  /// How a screen reader names [key] in English: the modifier symbols by
  /// their names (`⌘` is `Command`), any other key as it prints. Minimal's
  /// parts say [MinimalLocalizations.keyName], in the app's language.
  static String spokenName(String key) => _modifiers[key]?.$2 ?? key;

  static const Map<String, (IconData, String)> _modifiers = {
    '⌘': (LucideIcons.command, 'Command'),
    '⇧': (LucideIcons.arrowBigUp, 'Shift'),
    '⌥': (LucideIcons.option, 'Option'),
    '⌃': (LucideIcons.chevronUp, 'Control'),
  };

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.kbd], const {});
    final modifier = _modifiers[keyLabel];
    final ink = so.foregroundColor ?? t.mutedForeground;
    final type = so.text(
      t.mono.copyWith(fontSize: _CodeMetrics.kbdType).medium,
      ink,
    );
    final edge = so.sideColor;
    return Semantics(
      label: MinimalLocalizations.of(context).keyName(keyLabel),
      child: ExcludeSemantics(
        child: Container(
          constraints: so.boxConstraints(
            const BoxConstraints(
              minWidth: _CodeMetrics.kbdHeight,
              minHeight: _CodeMetrics.kbdHeight,
            ),
          ),
          padding:
              so.paddingIn(context) ??
              const EdgeInsets.symmetric(horizontal: _CodeMetrics.kbdPad),
          // The cap on the mark step: flat, a hairline all round. No light
          // falls on Minimal, so no edge is heavier than another.
          decoration: minimalFrame(
            so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark),
            fill: so.backgroundColor ?? t.muted,
            side:
                so.side ??
                (edge == null ? t.rule : t.rule.copyWith(color: edge)),
            shadows: so.lift(t, null),
          ),
          // Shrink to the label, centred in the cap's least square.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: modifier != null
                ? MinimalIcon(
                    modifier.$1,
                    size:
                        so.iconSize ??
                        MediaQuery.textScalerOf(context)
                            .scale(_CodeMetrics.kbdType),
                    color: so.iconColor ?? ink,
                  )
                : Text(
                    keyLabel,
                    style: type,
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('keyLabel', keyLabel))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A chord's caps side by side, announced as one shortcut.
class _Chord extends StatelessWidget {
  const _Chord(this.keys, {super.key, this.style});

  final String keys;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final caps = keys.split(' ').where((k) => k.isNotEmpty).toList();
    return Semantics(
      label: MinimalLocalizations.of(
        context,
      ).shortcut(caps.map(MinimalLocalizations.of(context).keyName).join(' ')),
      excludeSemantics: true,
      // A chord is a code: `⌘ K` reads left to right in every language.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in caps.indexed) ...[
            if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s2),
            MinimalKbd(key, style: style),
          ],
        ],
      ),
    );
  }
}

/// A shortcut's caps side by side ([MinimalKbd.shortcut]).
class _Shortcut extends StatelessWidget {
  const _Shortcut(this.keys, {super.key, this.style});

  final MenuSerializableShortcut keys;
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final caps = rawShortcutKeys(context, keys);
    return Semantics(
      label: MinimalLocalizations.of(context)
          .shortcut(rawShortcutLabel(context, keys, appleSymbols: false)),
      excludeSemantics: true,
      // Keys read left to right in every language, as a code does.
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, key) in caps.indexed) ...[
            if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s2),
            MinimalKbd(key, style: style),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<MenuSerializableShortcut>('keys', keys));
  }
}
