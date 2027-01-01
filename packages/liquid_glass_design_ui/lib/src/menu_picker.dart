import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawCapCenter;

import 'bar.dart' show inGlassBar;
import 'faint.dart';
import 'dim.dart' show Tinted, greyed;
import 'field_error.dart';
import 'glass.dart';
import 'laws.dart';
import 'line.dart';
import 'lists.dart' show RowEnd;
import 'mac_bezel.dart';
import 'menu.dart';
import 'menu_item.dart';
import 'on_glass.dart';
import 'sizes.dart';
import 'tone.dart' show onPane;
import 'tones.dart';

// Words that can't be used now: the tertiary label, as iPhone greys a .menu Picker that is off.
const _off = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

// On a grouped sheet's glass, short of its full height: the value in the label's colour, the chevrons a deeper blue in the light and a
// brighter one in the dark (at medium: black and 0, 123, 236; white and 35, 178, 252). With more contrast: not measured.
const _labelInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);
const _glassBlue = Tones(
  Color(0xFF007BEC),
  Color(0xFF23B2FC),
  Color(0xFF007BEC),
  Color(0xFF23B2FC),
);

/// One of a few values, chosen from a menu that opens out of a button, as SwiftUI's `Picker` in the menu style: the button shows the value
/// and a pair of chevrons, the menu lists every option and checks the one chosen.
///
/// As iPhone draws it in a page's content, the button is the value and the chevrons in the accent colour, on the page, fainter while held;
/// on a grouped [GlassSheet] short of its full height, where the sheet is glass, the value is in the label's colour and only the chevrons
/// in the accent, turning all accent as the grouped page colour comes. With [glass] it is a glass capsule instead, for a toolbar or over a photo. At the end of a [GlassListRow] its menu opens over it, as in
/// an iPhone list; standing alone on a page, under its words.
///
/// With a Mac's sizes ([GlassSizes]), off [glass], it is AppKit's pop-up button: a grey button 24 high, the value in the text's colour and a
/// chevron up over a chevron down at its end, as wide as its longest option unless it is given a width; in a list's row, as SwiftUI draws
/// a form's picker, the value with the chevrons in a grey disc after it.
///
/// It is a [GlassMenu]: a tap opens it, a finger that rests on it can slide on to an option and choose it by letting go, and the keys go
/// through the options. With a Mac's sizes it is 24 high, 28 on glass and 36 in a bar, its words 13, and a mouse and the keys open a Mac's
/// menu over it, the option chosen over the button's words. A screen reader hears a button named [semanticLabel] with the value after it. With [onChanged] null it can't be
/// used: grey, or faint on glass.
///
/// ```dart
/// GlassListRow(
///   title: const Text('Sort by'),
///   trailing: GlassMenuPicker<Sort>(
///     value: sort,
///     options: Sort.values,
///     labelOf: (option) => option.label,
///     onChanged: (next) => setState(() => sort = next),
///     semanticLabel: 'Sort by',
///   ),
/// )
/// ```
class GlassMenuPicker<T> extends StatelessWidget {
  /// Creates a picker of [value] among [options].
  const GlassMenuPicker({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelOf,
    this.semanticLabel,
    this.glass = false,
    this.kind = GlassKind.regular,
    this.errorText,
    this.brightness,
  });

  /// The option chosen.
  final T value;

  /// What can be chosen, in the menu's order.
  final List<T> options;

  /// Called with the option chosen. Null: it can't be used.
  final ValueChanged<T>? onChanged;

  /// An option's words, on the button and in the menu; its `toString` when null.
  final String Function(T option)? labelOf;

  /// What a screen reader calls it, before the value.
  final String? semanticLabel;

  /// Whether the button is glass, as in a toolbar or over a photo; off, as in a page's content, it is accent words on the page.
  final bool glass;

  /// Regular or clear glass for the button, with [glass].
  final GlassKind kind;

  /// What is wrong with the choice, in words under it, or null. A screen reader hears them as they come, and the field as invalid.
  final String? errorText;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // How far in its words start on glass and on AppKit's pop-up button, with a Mac's sizes.
  static const _deskStart = 12.0;

  String _label(T option) => labelOf?.call(option) ?? '$option';

  @override
  Widget build(BuildContext context) => FieldWithError(
    errorText: errorText,
    enabled: onChanged != null,
    start: glass ? (GlassSizes.isDesktopOf(context) ? _deskStart : 14) : 0,
    brightness: brightness,
    child: _picker(context),
  );

  Widget _picker(BuildContext context) {
    final onChanged = this.onChanged,
        shown = _label(value),
        sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
        s = MediaQuery.textScalerOf(context).scale(sizes.body);
    // Measured on an iPhone mid-screen, in a row and standing alone (the button 339 to 373.3, the menu from 339; 332 to 366.3, from 332):
    // the menu's top level with the top of a button the words' line (1.194 of the size) and 14 high round the words, 34.3, 39.3 and 41.7 at
    // 17, 21 and 23 points, and so under its name at accessibility 2 (93.3 for the words 100.7 to 140.4); its end 13.6 points past the
    // chevrons standing alone. Near the top of the screen it keeps under the safe area.
    final under = glass ? null : -(.597 * s + 7);
    Widget menu(Widget child, {bool framed = false, double? over}) =>
        GlassMenu.internal(
          kind: kind,
          glass: glass,
          framed: framed,
          shape: framed
              ? const GlassShape.rounded(macCorner)
              : const GlassShape.capsule(),
          below: under,
          over: over ?? (glass ? _deskStart : 0),
          brightness: brightness,
          semanticLabel: semanticLabel == null
              ? shown
              : '$semanticLabel, $shown',
          // Values keep their order wherever the menu opens, as one looks for them by it.
          fixedOrder: true,
          items: [
            if (onChanged != null)
              for (final option in options)
                GlassMenuItem(
                  label: _label(option),
                  checked: option == value,
                  onPressed: () => onChanged(option),
                ),
          ],
          // The value is in the button's name.
          child: ExcludeSemantics(child: child),
        );
    if (!glass && desk) {
      final labels = [for (final option in options) _label(option)];
      var chosen = options.indexOf(value);
      if (chosen < 0) {
        labels.add(shown);
        chosen = labels.length - 1;
      }
      final inRow = RowEnd.of(context);
      return menu(
        _MacPopUp(
          labels: labels,
          chosen: chosen,
          off: onChanged == null,
          inRow: inRow,
          size: sizes.body,
          brightness: brightness,
        ),
        framed: true,
        over: inRow ? 0 : _deskStart,
      );
    }
    if (!glass) {
      return TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          final ground = OnSheet.groundOf(context),
              onGlass = onChanged != null && ground != null && !ground.shown;
          final ink = onChanged == null
              ? _off.at(dark, strong)
              : (onGlass
                    ? _labelInk.at(dark, strong)
                    : controlTone(context, dark, strong, Tinted.words));
          final chevrons = onGlass
              ? _chevronsOnGlass(context, dark, strong)
              : ink;
          // Measured on iPhone at 17-point text: the chevrons 7 points after the words, in the words' colour.
          return menu(
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: desk ? 24 : 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 7 / 17 * s,
                children: [
                  Flexible(
                    child: SystemLine.own(
                      child: Text(
                        shown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: sizes.body, color: ink),
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: Size(.56 * s, .9 * s),
                    painter: _ChevronsPainter(chevrons, s, plain: true),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
    final words = SystemLine.own(
      child: Text(
        shown,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: sizes.body),
      ),
    );
    return Faint(
      off: onChanged == null,
      child: menu(
        ConstrainedBox(
          constraints: desk && !inGlassBar(context)
              ? const BoxConstraints(minHeight: 28, minWidth: 28)
              : const BoxConstraints(minHeight: 36, minWidth: 36),
          child: Padding(
            padding: desk
                ? const EdgeInsetsDirectional.only(start: _deskStart, end: 10)
                : const EdgeInsetsDirectional.only(start: 14, end: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Flexible(child: desk ? RawCapCenter(child: words) : words),
                Builder(
                  builder: (context) => CustomPaint(
                    size: Size(.56 * s, .9 * s),
                    painter: _ChevronsPainter(
                      DefaultTextStyle.of(context).style.color ??
                          const Color(0xFF000000),
                      s,
                    ),
                  ),
                ),
              ],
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
      ..add(StringProperty('value', _label(value)))
      ..add(IterableProperty('options', options.map(_label)))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('glass', value: glass, ifTrue: 'on glass'));
  }
}

// A Mac's pop-up button, as AppKit draws it off screen (macOS 27.3, at 2 pixels a point): the grey ground 24 high and 6 round at its
// corners, darker while held; its words 12 in from its start, the chevrons' middle 13.75 in from its end and 22.15 past the end of the
// longest option's words, so that it is as wide as that one with 47.9 more (148.5 for 'Workshop series' at 100.6). In a list's row, as
// SwiftUI draws a grouped form's picker: no ground behind the value, the chevrons in a grey disc 20 across, 12.5 after the value.
class _MacPopUp extends StatefulWidget {
  const _MacPopUp({
    required this.labels,
    required this.chosen,
    required this.off,
    required this.inRow,
    required this.size,
    required this.brightness,
  });

  final List<String> labels;
  final int chosen;
  final bool off, inRow;
  final double size;
  final Brightness? brightness;

  @override
  State<_MacPopUp> createState() => _MacPopUpState();
}

class _MacPopUpState extends State<_MacPopUp> {
  bool _down = false;

  void _up() => mounted && _down ? setState(() => _down = false) : null;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: widget.off ? null : (_) => setState(() => _down = true),
    onPointerUp: (_) => _up(),
    onPointerCancel: (_) => _up(),
    child: TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final ink = (widget.off ? macOffInk : macInk).at(dark, strong),
            ground =
                (widget.off
                        ? macOffGround
                        : _down
                        ? macHeld
                        : macGround)
                    .at(dark, strong);
        Widget words(String text) => RawCapCenter(
          child: SystemLine.own(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: widget.size, color: ink),
            ),
          ),
        );
        final chevrons = MacPopUpChevrons(color: ink);
        if (widget.inRow) {
          // SwiftUI's picker in a form: the value, 12.5 and a disc of 20 holding the chevrons, its edge 3.5 further in than a switch's or a
          // stepper's.
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 3.5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: words(widget.labels[widget.chosen])),
                const SizedBox(width: 12.5),
                DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: ground,
                  ),
                  child: SizedBox.square(
                    dimension: 20,
                    child: Center(child: chevrons),
                  ),
                ),
              ],
            ),
          );
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ground,
              borderRadius: const BorderRadius.all(Radius.circular(macCorner)),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                GlassMenuPicker._deskStart,
                2,
                13.75 - 4,
                2,
              ),
              // As wide as the longest option, or as the room it is given, its chevrons at the end.
              child: IntrinsicWidth(
                child: Row(
                  children: [
                    Expanded(
                      child: IndexedStack(
                        index: widget.chosen,
                        alignment: AlignmentDirectional.centerStart,
                        children: [for (final l in widget.labels) words(l)],
                      ),
                    ),
                    const SizedBox(width: 22.15 - 4),
                    chevrons,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

Color _chevronsOnGlass(BuildContext context, double dark, double strong) =>
    onPane(
      context,
      greyed(
        context,
        systemBlue(context)
            ? _glassBlue.at(dark, strong)
            : accentTone(context, dark, strong),
        Tinted.words,
      ),
      dark,
    );

// A chevron up over a chevron down, apart: what a menu picker's button shows after its value. On glass they are at 60 % of the words'
// strength; [plain], on the page, they are as iPhone draws them, in the words' colour, 8.7 points wide and 12.7 from tip to tip.
class _ChevronsPainter extends CustomPainter {
  const _ChevronsPainter(this.color, this.s, {this.plain = false});

  final Color color;
  final double s;
  final bool plain;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final (w, h, gap, t) = plain
        ? (.51 * s, .256 * s, .235 * s, .083 * s)
        : (.4 * s, .17 * s, .3 * s, .09 * s);
    final line = Paint()
      ..color = plain ? color : color.withValues(alpha: color.a * .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = t
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final up = middle.dy - gap / 2, down = middle.dy + gap / 2;
    canvas
      ..drawPath(
        Path()
          ..moveTo(middle.dx - w / 2, up)
          ..lineTo(middle.dx, up - h)
          ..lineTo(middle.dx + w / 2, up),
        line,
      )
      ..drawPath(
        Path()
          ..moveTo(middle.dx - w / 2, down)
          ..lineTo(middle.dx, down + h)
          ..lineTo(middle.dx + w / 2, down),
        line,
      );
  }

  @override
  bool shouldRepaint(_ChevronsPainter old) =>
      old.color != color || old.s != s || old.plain != plain;
}
