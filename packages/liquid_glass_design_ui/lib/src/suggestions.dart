import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'change.dart' show ReadGlass;
import 'glass.dart';
import 'sizes.dart';
import 'tones.dart';

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

/// Which of Apple's lists of suggestions a field shows under it: on a phone iOS's search suggestions, the options in the accent between
/// hairlines in rows of 52; on an iPad iPadOS's pop-up of glass, rows of 38; with a Mac's sizes ([GlassSizes]) the list of AppKit's combo
/// box, rows of 18 at the field's bottom edge, the one the keys are on filled with the accent. Not exported.
enum SuggestionKind {
  /// iOS's, on a phone.
  phone,

  /// iPadOS's, on a wide screen.
  pad,

  /// AppKit's, with a Mac's sizes.
  desk;

  /// The one for [context].
  static SuggestionKind of(BuildContext context) =>
      GlassSizes.isDesktopOf(context)
      ? desk
      : MediaQuery.sizeOf(context).shortestSide >= 600
      ? pad
      : phone;

  // How far under the field, how round, and the room above and below the rows.
  ({double gap, double round, double pad}) get _panel => switch (this) {
    phone => (gap: 6, round: 26, pad: 0),
    pad => (gap: 7, round: 20, pad: 8),
    desk => (gap: 2, round: 10, pad: 5),
  };
}

/// The glass round a list of suggestions. Not exported.
class SuggestionPanel extends StatelessWidget {
  /// Puts [list] on the glass of [kind].
  const SuggestionPanel({
    super.key,
    required this.kind,
    required this.list,
    this.brightness,
  });

  /// Whose list it is.
  final SuggestionKind kind;

  /// The rows.
  final Widget list;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final panel = kind._panel;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: panel.gap),
      // Dark enough at night for its words over a white page or a photograph, as a menu's.
      child: ReadGlass(
        child: Glass(
          shape: GlassShape.rounded(panel.round),
          brightness: brightness,
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(panel.round),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: panel.pad),
              child: list,
            ),
          ),
        ),
      ),
    );
  }
}

/// One suggestion: its icon and words, marked while the keys are on it or a finger presses it. Not exported.
///
/// On a phone or an iPad the keys' row is marked only once keys are used: a list a finger opened marks none.
class SuggestionRow extends StatelessWidget {
  /// A row of [kind]'s list.
  const SuggestionRow({
    super.key,
    required this.kind,
    required this.label,
    required this.states,
    this.icon,
    this.icons = false,
    this.first = false,
    this.brightness,
  });

  /// Whose list it is.
  final SuggestionKind kind;

  /// Its words.
  final String label;

  /// As the list gives them: focused while the keys are on it, pressed, disabled.
  final Set<WidgetState> states;

  /// A small mark before the words; null: none.
  final Widget? icon;

  /// Whether any row has an icon: then every row keeps its room, so that the words stand in line.
  final bool icons;

  /// Whether it is the list's first row: a phone's list has a hairline above every other.
  final bool first;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final keys =
        kind == SuggestionKind.desk ||
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    final marked =
            (keys && states.contains(WidgetState.focused)) ||
            states.contains(WidgetState.pressed),
        off = states.contains(WidgetState.disabled);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ink = Color.lerp(_black, _white, dark)!;
        final Widget row = switch (kind) {
          SuggestionKind.phone => _phone(
            context,
            scaler,
            ink,
            dark,
            strong,
            marked,
            off,
          ),
          SuggestionKind.pad => _pad(scaler, ink, marked, off),
          SuggestionKind.desk => _desk(
            context,
            scaler,
            ink,
            dark,
            strong,
            marked,
            off,
          ),
        };
        return MouseRegion(
          cursor: off ? MouseCursor.defer : SystemMouseCursors.click,
          child: row,
        );
      },
    );
  }

  Widget _words(double size, Color color) => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: size,
      height: 1.2,
      color: color,
      decoration: TextDecoration.none,
    ),
  );

  Widget _lead(TextScaler scaler, double box, double size, Color color) =>
      SizedBox(
        width: scaler.scale(box),
        child: IconTheme.merge(
          data: IconThemeData(size: size, color: color, applyTextScaling: true),
          child: Center(child: icon ?? const SizedBox.shrink()),
        ),
      );

  // iOS's search suggestions: words of 17 points in the accent, rows of 52, a hairline above each but the first from 16 in to 16 from the
  // end; a grey band while pressed.
  Widget _phone(
    BuildContext context,
    TextScaler scaler,
    Color ink,
    double dark,
    double strong,
    bool marked,
    bool off,
  ) {
    final accent = RawPalette.readableTone(
      accentTone(context, dark, strong),
      on: [dark > .5 ? const Color(0xFF1C1C1E) : _white],
      ratio: 4.6,
    );
    final color = off ? accent.withValues(alpha: .35) : accent;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: marked ? ink.withValues(alpha: dark > .5 ? .12 : .08) : null,
      ),
      child: Stack(
        children: [
          if (!first)
            PositionedDirectional(
              start: 16,
              end: 16,
              top: 0,
              child: SizedBox(
                height: .5,
                child: ColoredBox(
                  color: ink.withValues(alpha: dark > .5 ? .16 : .1),
                ),
              ),
            ),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: 52 + scaler.scale(17) - 17),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: Row(
                spacing: 8,
                children: [
                  if (icons) _lead(scaler, 24, 19, color),
                  Expanded(child: _words(17, color)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // iPadOS's pop-up: words of 17 points in the page's ink, rows of 38, the icons' room 21 in and the words 10 after it; a grey band while
  // the keys are on it or it is pressed.
  Widget _pad(TextScaler scaler, Color ink, bool marked, bool off) {
    final color = off ? ink.withValues(alpha: .3) : ink;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: marked ? ink.withValues(alpha: .1) : null,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: 38 + scaler.scale(17) - 17),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 13,
              end: 12,
              top: 6,
              bottom: 6,
            ),
            child: Row(
              spacing: 10,
              children: [
                if (icons) _lead(scaler, 24, 17, color),
                Expanded(child: _words(17, color)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // AppKit's combo box: words of 13 points, rows of 18 inset by 5, the one the keys or the pointer are on filled with the accent, its words
  // white.
  Widget _desk(
    BuildContext context,
    TextScaler scaler,
    Color ink,
    double dark,
    double strong,
    bool marked,
    bool off,
  ) {
    final color = marked
        ? _white
        : off
        ? ink.withValues(alpha: .25)
        : ink.withValues(alpha: .85);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: marked
              ? RawPalette.readableTone(
                  accentUnderWhite(context, dark, strong),
                  on: const [_white],
                  ratio: 4.6,
                )
              : null,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(18, scaler.scale(13) + 3),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 15,
              end: 10,
              top: 1,
              bottom: 1,
            ),
            child: Row(
              spacing: 5,
              children: [
                if (icons) _lead(scaler, 16, 13, color),
                Expanded(child: _words(13, color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
