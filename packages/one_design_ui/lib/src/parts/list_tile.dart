import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart' show OneCheckbox, OneRadio;
import 'common.dart';
import 'kit.dart' show OneDivider;
import 'row_layout.dart';

/// A row of a list, with a title, a second line, and something at its start and
/// its end. For a setting, [value] shows what is chosen.
///
/// For on and off, put a [OneSwitch] at its end; if a press on the row opens
/// something else, set [split] too.
///
/// ```dart
/// OneListTile(
///   title: const Text('Week starts on'),
///   value: const Text('Monday'),
///   onTap: chooseDay,
/// )
/// ```
///
/// {@category Containers}
class OneListTile extends StatelessWidget {
  /// A row with [title].
  const OneListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.split = false,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The second line.
  final Widget? subtitle;

  /// What is chosen for this setting, in the accent colour, in place of
  /// [subtitle].
  final Widget? value;

  /// What is before the title, such as an icon or a picture.
  final Widget? leading;

  /// What is at the end, such as a switch or a value.
  final Widget? trailing;

  /// Whether there is a short line before [trailing], for a row that opens
  /// something while the control at its end is pressed by itself.
  final bool split;

  /// Called when pressed; null: it can't be pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is the chosen one.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null reads the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.listTileStyle]: the background, the text,
  /// the icons, the corners, the space inside, the smallest size and the mouse
  /// cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).listTileStyle];
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          OnePart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    // A control in the row keeps a node of its own, which a screen reader
    // reaches apart: a press there isn't a press on the row.
    final alone = leading == null && trailing == null;
    return OneRowPress(
      builder: (context, own, inside) => RawButton(
        onPressed: enabled ? onTap ?? () {} : null,
        onLongPress: enabled ? onLongPress : null,
        selected: selected,
        semanticSelected: selected ? true : null,
        semanticLabel: semanticLabel,
        mergeSemantics: alone,
        focusNode: focusNode,
        statesController: statesController,
        mouseCursor: OnePart.cursor(layers, enabled: enabled),
        builder: (context, states, _) => OnePressable(
          merges: alone,
          child: inside(_row(OnePart(context, layers, own(states)))),
        ),
      ),
    );
  }

  Widget _row(OnePart part) => _Row(tile: this, part: part);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.tile, required this.part});

  final OneListTile tile;
  final OnePart part;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final least = part.look.minimumSize;
    final place = OneRowPlace.of(context);
    final second = tile.value ?? tile.subtitle;
    final end = tile.trailing;
    final lead = tile.leading;
    final inner = part
        .padding(
          EdgeInsetsDirectional.fromSTEB(
            lead == null ? 18 : 17,
            part.room(11.5),
            18,
            part.room(11.5),
          ),
        )
        .resolve(part.direction);
    final face = part
        .face(
          OneFace(
            fill: tile.selected ? c.chosen : c.card.withValues(alpha: 0),
            lineGap: oneInside,
          ),
          rim: false,
        )
        .copyWith(edgeWidth: 0);
    final name = part.text(type.body, part.ink(c.ink));
    final row = OneSurface(
      states: part.states,
      feel: part.feel,
      isQuiet: place.apart && !tile.selected,
      corners: part.isFocused || place.apart
          ? OneRoundedCorners.all
          : place.corners,
      face: part.isFocused
          ? face.copyWith(radius: 14, smooth: 0)
          : place.apart
          ? face.copyWith(radius: 14 * part.feel.corners!, smooth: 0)
          : face,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height(second == null ? 52 : 70),
        ),
        child: Padding(
          padding: EdgeInsets.only(left: inner.left, right: inner.right),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.ink), size: 21),
            child: OneRowLayout(
              lead: lead == null
                  ? null
                  : ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 31),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: lead,
                      ),
                    ),
              gap: 14.5,
              room: inner.vertical / 2,
              // A box or a ring stands where an icon does.
              leadWidth: lead is OneCheckbox || lead is OneRadio ? 31 : null,
              words: OneInRow(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle(
                      style: tile.selected ? oneWeight(name, 600) : name,
                      child: tile.title,
                    ),
                    if (second != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: DefaultTextStyle(
                          style: type.secondary.copyWith(
                            color: part.isDisabled
                                ? c.inkOff
                                : tile.value == null
                                ? c.inkMuted
                                : part.accentInk,
                          ),
                          child: second,
                        ),
                      ),
                  ],
                ),
              ),
              end: end == null
                  ? null
                  : DefaultTextStyle(
                      style: type.secondary.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.end,
                      child: OneInRow(
                        child: tile.split
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 13,
                                children: [
                                  const OneSplit(),
                                  Flexible(child: end),
                                ],
                              )
                            : end,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    if (!place.ruled) return row;
    // The line over the row, from where its words begin.
    return Stack(
      children: [
        row,
        PositionedDirectional(
          start: lead == null ? 16 : 63,
          end: 16,
          top: 0,
          child: const OneDivider(),
        ),
      ],
    );
  }
}

/// Tells a row which corners it has in its group.
class OneRowPlace extends InheritedWidget {
  /// [child] in a row with [corners].
  const OneRowPlace({
    super.key,
    required this.corners,
    this.ruled = false,
    this.apart = false,
    required super.child,
  });

  /// The round corners of the row.
  final OneRoundedCorners corners;

  /// Whether there is a line above it.
  final bool ruled;

  /// Whether it is on no card, so that it has a small background of its own.
  final bool apart;

  static const OneRowPlace _alone = OneRowPlace(
    corners: OneRoundedCorners.all,
    apart: true,
    child: SizedBox.shrink(),
  );

  /// The position of the row at [context].
  static OneRowPlace of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneRowPlace>() ?? _alone;

  @override
  bool updateShouldNotify(OneRowPlace old) =>
      corners != old.corners || ruled != old.ruled || apart != old.apart;
}
