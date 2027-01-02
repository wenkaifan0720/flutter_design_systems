import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'looks.dart';
import 'menu.dart';
import 'start_menu_looks.dart';
import 'unroll.dart';

/// A row of a [WinXpStartMenu]: an app, a place or a command.
///
/// ```dart
/// WinXpStartEntry(
///   icon: const WinXpIcon(WinXpIcons.check),
///   label: 'Today',
///   detail: '5 tasks',
///   onPressed: openToday,
/// )
/// ```
///
/// {@category Windows}
class WinXpStartEntry extends WinXpMenuEntry {
  /// A row with [label], or one that opens a menu with `children`. Without
  /// [onPressed] and `children` it is switched off.
  ///
  /// The [icon] is 32 pixels large in the first column, and 24 in the second one
  /// and at the foot. In the first column the [detail] is a second line, which
  /// makes [label] bold.
  const WinXpStartEntry({
    super.icon,
    required super.label,
    super.detail,
    super.children,
    super.onPressed,
  });

  /// A line between two groups.
  const WinXpStartEntry.divider() : super.divider();

  /// The button that leaves the computer to somebody else, for
  /// [WinXpStartMenu.actions].
  const WinXpStartEntry.logOff({required super.label, super.onPressed})
    : super(icon: const _OffIcon(turnsOff: false));

  /// The red button that turns the computer off, for
  /// [WinXpStartMenu.actions].
  const WinXpStartEntry.turnOff({required super.label, super.onPressed})
    : super(icon: const _OffIcon(turnsOff: true));
}

/// The menu of a [WinXpStartButton]: who is there, the apps in the first
/// column, the places in the second, and at the foot how to leave.
///
/// ```dart
/// WinXpStartMenu(
///   picture: const ColoredBox(color: Color(0xFF7BA2E7)),
///   name: const Text('Dana'),
///   pinned: [
///     WinXpStartEntry(label: 'Today', detail: '5 tasks', onPressed: openToday),
///   ],
///   recent: [WinXpStartEntry(label: 'Notes', onPressed: openNotes)],
///   programs: WinXpStartEntry(
///     label: 'All &Programs',
///     children: [WinXpMenuEntry(label: 'Calendar', onPressed: openCalendar)],
///   ),
///   places: [WinXpStartEntry(label: 'My Projects', onPressed: openProjects)],
///   actions: [
///     WinXpStartEntry.logOff(label: '&Log Off', onPressed: logOff),
///     WinXpStartEntry.turnOff(label: 'T&urn Off', onPressed: turnOff),
///   ],
///   builder: (context, anchor) => WinXpStartButton(
///     onPressed: anchor.toggle,
///     child: const Text('start'),
///   ),
/// )
/// ```
///
/// The arrow keys go up and down in a column and across to the other one, a
/// letter goes to the next row that begins with it, and Escape closes the menu.
///
/// {@category Windows}
class WinXpStartMenu extends StatelessWidget {
  /// A menu for the button that [builder] builds.
  const WinXpStartMenu({
    super.key,
    this.picture,
    required this.name,
    this.pinned = const [],
    this.recent = const [],
    this.programs,
    this.places = const [],
    this.actions = const [],
    required this.builder,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
  });

  /// The picture of the person, 48 by 48 pixels, in its frame; null for none.
  final Widget? picture;

  /// The name of the person, usually a [Text].
  final Widget name;

  /// The apps that always stay at the top of the first column.
  final List<WinXpStartEntry> pinned;

  /// The apps below them, such as the last ones that were used.
  final List<WinXpStartEntry> recent;

  /// The row with the green arrow below the first column, whose `children` are
  /// all the apps; null for none.
  final WinXpStartEntry? programs;

  /// The second column. The words of its first group are bold.
  final List<WinXpStartEntry> places;

  /// The buttons at the foot, usually [WinXpStartEntry.logOff] and
  /// [WinXpStartEntry.turnOff].
  final List<WinXpStartEntry> actions;

  /// Builds the button, usually a [WinXpStartButton]. Open the menu with
  /// `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WinXpThemeData.taskbarStyle].
  ///
  /// Uses only `backgroundColor`, for the head and the foot, and `textStyle`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) => WinXpMenuFocus(
    child: RawPopover(
      motion: winXpMotionOf(context),
      closeMotion: RawMotion.none,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      onOpenChanged: onOpenChanged,
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.start,
        gap: 0,
        margin: 0,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      anchorBuilder: (context, anchor) => WinXpOpened(
        isOpen: anchor.isOpen,
        child: WinXpMenuFocus.page(
          child: Builder(builder: (context) => builder(context, anchor)),
        ),
      ),
      overlayBuilder: (context, info) => WinXpFadeIn(
        animation: info.animation,
        child: _Panel(menu: this, info: info),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('pinned', pinned.length))
      ..add(IntProperty('recent', recent.length))
      ..add(IntProperty('places', places.length))
      ..add(IntProperty('actions', actions.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

// Where a row stands.
enum _Part { apps, programs, places, actions }

// A row with its place in the menu, and its entry, which closes the menu first.
typedef _Row = ({
  int index,
  _Part part,
  WinXpStartEntry entry,
  WinXpMenuEntry closing,
  bool isBold,
});

// The open menu.
class _Panel extends StatelessWidget {
  const _Panel({required this.menu, required this.info});

  final WinXpStartMenu menu;
  final RawPopoverInfo info;

  static const TextStyle _name = TextStyle(
    fontFamily: 'packages/$winXpFontPackage/$winXpStartFamily',
    fontFamilyFallback: [rawKeySignsFamily],
    fontSize: 17.4,
    fontWeight: FontWeight.w600,
    height: 1.2,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: -.75,
    decoration: TextDecoration.none,
  );

  List<_Row> _rows() {
    final rows = <_Row>[];
    void add(_Part part, List<WinXpStartEntry> entries) {
      var isFirstGroup = true;
      for (final entry in entries) {
        if (entry.divider) isFirstGroup = false;
        rows.add((
          index: rows.length,
          part: part,
          entry: entry,
          closing: winXpClosing(entry, info),
          isBold: switch (part) {
            _Part.apps => entry.detail != null,
            _Part.programs => true,
            _Part.places => isFirstGroup,
            _Part.actions => false,
          },
        ));
      }
    }

    add(_Part.apps, [
      ...menu.pinned,
      if (menu.pinned.isNotEmpty && menu.recent.isNotEmpty)
        const WinXpStartEntry.divider(),
      ...menu.recent,
    ]);
    add(_Part.programs, [?menu.programs]);
    add(_Part.places, menu.places);
    add(_Part.actions, menu.actions);
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([menu.style, theme.taskbarStyle], const {});
    final words = look.text(theme.textTheme.body);
    final times = winXpTimesOf(context, words);
    final rows = _rows();
    List<_Row> of(_Part part) => [
      for (final row in rows)
        if (row.part == part) row,
    ];
    final overlay = Overlay.of(context).context.findRenderObject();
    final below = overlay is RenderBox && overlay.hasSize
        ? math.max(0.0, overlay.size.height - info.anchorRect.top)
        : 0.0;

    return WinXpMenuLetters(
      entries: [for (final row in rows) row.closing],
      builder: (context, letters) {
        Widget place(_Row row) => row.entry.divider
            ? _Line(isPlaces: row.part == _Part.places, times: times)
            : _Entry(row: row, letters: letters, words: words, times: times);
        final first = [for (final row in of(_Part.apps)) place(row)];
        final programs = of(_Part.programs);
        final actions = of(_Part.actions);
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: (_, event) => _key(context, event, rows, letters),
          // Their menus stay above the bar, as this one does.
          child: RawPopoverPadding(
            padding: RawPopoverPadding.of(context).copyWith(bottom: below),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.min(info.maxSize.width, grid.size(380 * times)),
                maxHeight: info.maxSize.height,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _head(context, look.backgroundColor, times),
                  Flexible(
                    child: WinXpPaint(
                      painter: (canvas) {
                        final w = canvas.width, h = canvas.height;
                        final half = w ~/ 2;
                        canvas
                          ..surface(
                            winXpStartColumnLook(
                              c,
                              surface: look.backgroundColor,
                            ),
                            area: (x: 0, y: 0, w: half, h: h),
                          )
                          ..surface(
                            winXpStartPlacesLook(
                              c,
                              surface: look.backgroundColor,
                            ),
                            area: (x: half, y: 0, w: w - half, h: h),
                          )
                          ..surface(
                            winXpStartRuleLook(c),
                            area: (x: 0, y: 0, w: w, h: 2),
                          );
                      },
                      child: winXpPadding(
                        context,
                        SingleChildScrollView(
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // With the edges, two halves.
                                Expanded(
                                  flex: 188,
                                  child: winXpPadding(
                                    context,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        ...first,
                                        const Spacer(),
                                        for (final row in programs) ...[
                                          if (first.isNotEmpty)
                                            _Line(
                                              isPlaces: false,
                                              isLast: true,
                                              times: times,
                                            ),
                                          place(row),
                                        ],
                                      ],
                                    ),
                                    top: 4 * times,
                                    bottom: programs.isEmpty ? 4 * times : 0,
                                  ),
                                ),
                                Expanded(
                                  flex: 189,
                                  child: winXpPadding(
                                    context,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (final row in of(_Part.places))
                                          place(row),
                                      ],
                                    ),
                                    start: 1,
                                    top: 4 * times,
                                    bottom: 4 * times,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        start: 2,
                        top: 2,
                        end: 1,
                      ),
                    ),
                  ),
                  WinXpPaint(
                    minSize: (0, 41 * times),
                    painter: (canvas) => canvas.surface(
                      winXpStartFootLook(c, surface: look.backgroundColor),
                    ),
                    child: winXpPadding(
                      context,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          for (final row in actions)
                            Flexible(child: place(row)),
                        ],
                      ),
                      start: 6 * times,
                      top: 4 * times,
                      end: 5 * times,
                      bottom: 5 * times,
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

  Widget _head(BuildContext context, Color? surface, int times) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final picture = menu.picture;
    final dot = grid.devicePixels.toDouble();
    return WinXpPaint(
      minSize: (0, 65 * times),
      painter: (canvas) =>
          canvas.surface(winXpStartHeadLook(c, surface: surface)),
      child: winXpPadding(
        context,
        Row(
          children: [
            if (picture != null)
              ExcludeSemantics(
                child: WinXpPaint(
                  painter: (canvas) => canvas.surface(
                    winXpStartFrameLook(c),
                    area: (x: 0, y: 0, w: 56, h: 56),
                    times: times,
                  ),
                  child: winXpPadding(
                    context,
                    SizedBox.square(
                      dimension: grid.size(48 * times),
                      child: ClipRect(child: picture),
                    ),
                    start: 2 * times,
                    top: 2 * times,
                    end: 2 * times,
                    bottom: 2 * times,
                  ),
                ),
              ),
            Expanded(
              child: winXpPadding(
                context,
                winXpLabel(
                  context,
                  menu.name,
                  style: _name
                      .apply(
                        fontSizeFactor: times * grid.unit,
                        letterSpacingFactor: times * grid.unit,
                      )
                      .copyWith(
                        shadows: [
                          Shadow(
                            color: const Color(0xA0001C5A),
                            offset: Offset(
                              menu._isRtl(context) ? -dot : dot,
                              dot,
                            ),
                            blurRadius: 2 * dot,
                          ),
                        ],
                      ),
                  color: c.onTitle,
                ),
                start: 8 * times,
                end: 8 * times,
                bottom: 4 * times,
              ),
            ),
          ],
        ),
        start: 7 * times,
        top: 7 * times,
        end: 7 * times,
        bottom: 6 * times,
      ),
    );
  }

  static KeyEventResult _key(
    BuildContext context,
    KeyEvent event,
    List<_Row> rows,
    WinXpMenuLettersState letters,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final now = rows.where((row) => letters.nodeOf(row.index).hasPrimaryFocus);
    if (now.isEmpty) return KeyEventResult.ignored;
    final from = now.first;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    List<_Row> open(bool Function(_Part part) isIn) => [
      for (final row in rows)
        if (row.closing.enabled && !row.entry.divider && isIn(row.part)) row,
    ];
    final foot = open((part) => part == _Part.actions);
    final places = open((part) => part == _Part.places);
    final apps = open((part) => part == _Part.apps || part == _Part.programs);
    final column = switch (from.part) {
      _Part.actions => foot,
      _Part.places => places,
      _Part.apps || _Part.programs => apps,
    };
    final at = column.indexOf(from);

    // The row of [others] beside the one that has the focus.
    _Row? beside(List<_Row> others) {
      double middle(_Row row) {
        final box = letters.nodeOf(row.index).context?.findRenderObject();
        return box is RenderBox && box.attached
            ? box.localToGlobal(box.size.center(Offset.zero)).dy
            : 0;
      }

      final here = middle(from);
      _Row? nearest;
      for (final row in others) {
        if (nearest == null ||
            (middle(row) - here).abs() < (middle(nearest) - here).abs()) {
          nearest = row;
        }
      }
      return nearest;
    }

    final _Row? to;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        to = from.part == _Part.actions
            ? [...apps, ...places].firstOrNull
            : column.elementAtOrNull(at + 1) ??
                  foot.firstOrNull ??
                  column.first;
      case LogicalKeyboardKey.arrowUp:
        to = from.part == _Part.actions
            ? [...apps, ...places].lastOrNull
            : at > 0
            ? column[at - 1]
            : foot.firstOrNull ?? column.last;
      case LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowRight:
        final forward =
            (event.logicalKey == LogicalKeyboardKey.arrowRight) != isRtl;
        to = switch (from.part) {
          _Part.actions =>
            forward
                ? column.elementAtOrNull(at + 1)
                : at > 0
                ? column[at - 1]
                : null,
          _Part.places => forward ? null : beside(apps),
          _Part.apps || _Part.programs => forward ? beside(places) : null,
        };
      default:
        return KeyEventResult.ignored;
    }
    if (to != null) {
      FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
        letters.nodeOf(to.index),
        alignmentPolicy: to.index > from.index
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    }
    return KeyEventResult.handled;
  }
}

extension on WinXpStartMenu {
  bool _isRtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;
}

// One row, which is pressed or opens its menu.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.row,
    required this.letters,
    required this.words,
    required this.times,
  });

  final _Row row;
  final WinXpMenuLettersState letters;
  final TextStyle words;
  final int times;

  @override
  Widget build(BuildContext context) {
    final entry = row.closing;
    final node = letters.nodeOf(row.index);
    if (entry.isSubmenu) {
      return winXpSubmenuRow(
        context,
        entry: entry,
        focusNode: node,
        style: null,
        onOpenChanged: (isOpen) => letters.setOpen(row.index, isOpen),
        itemBuilder: (states) => _build(context, states),
      );
    }
    return RawMenuRow(
      onPressed: entry.onPressed,
      focusNode: node,
      semanticLabel: entry.label,
      mouseCursor: SystemMouseCursors.basic,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, Set<WidgetState> states) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final disabled = states.contains(WidgetState.disabled);
    final lit =
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed) ||
        states.contains(WidgetState.selected);
    final part = row.part;
    final isAction = part == _Part.actions;
    final ink = isAction
        ? c.onTitle.withValues(alpha: disabled ? .5 : 1)
        : disabled
        ? c.disabledText
        : lit
        ? c.onSelection
        : part == _Part.places
        ? winXpStartPlaceText(c)
        : winXpStartAppText(c);
    final bold = row.isBold
        ? words.merge(
            TextStyle(
              fontFamily: theme.textTheme.title.fontFamily,
              fontWeight: theme.textTheme.title.fontWeight,
            ),
          )
        : words;
    final label = winXpLabel(
      context,
      winXpEntryWords(row.closing),
      style: bold,
      color: ink,
      maxLines: isAction ? 1 : 2,
    );
    final detail = row.entry.detail;
    final icon = row.entry.icon;
    final (height, size, gap) = switch (part) {
      _Part.apps => (40, 32, 3),
      _Part.programs => (35, 32, 3),
      _Part.places => (32, 24, 3),
      _Part.actions => (32, 24, 3),
    };
    // The colour of what is chosen doesn't reach the edges of the row, but the
    // pointer finds no room between two rows.
    final (start, top, end) = switch (part) {
      _Part.apps || _Part.programs => (6, 2, 6),
      _Part.places => (4, 1, 4),
      _Part.actions => (3, 1, 3),
    };
    final inside = switch (part) {
      _Part.apps || _Part.programs => 2,
      _Part.places => 3,
      _Part.actions => 3,
    };
    final high = winXpRowHeight(context, height * times);
    return WinXpPaint(
      minSize: (0, high),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        if (lit && !disabled) {
          canvas.rect(
            start * times,
            top * times,
            w - (start + end) * times,
            h - 2 * top * times,
            isAction ? c.onTitle.withValues(alpha: .22) : c.selection,
          );
        }
        if (part == _Part.places && row.closing.isSubmenu) {
          canvas.surface(
            winXpSubmenuSign(ink),
            area: (x: w - 14 * times, y: (h - 7 * times) ~/ 2, w: 4, h: 7),
            times: times,
          );
        }
      },
      child: winXpPadding(
        context,
        Row(
          mainAxisSize: isAction ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (icon != null)
              ExcludeSemantics(
                child: WinXpAlign(
                  height: high,
                  child: winXpIcon(
                    context,
                    icon,
                    times: times,
                    size: size,
                    disabled: disabled,
                    color: ink,
                  ),
                ),
              )
            else if (!isAction)
              SizedBox(width: WinXpGrid.of(context).size(size * times)),
            Flexible(
              child: winXpPadding(
                context,
                WinXpAlign(
                  height: high,
                  alignment: AlignmentDirectional.centerStart,
                  child: detail == null
                      ? label
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label,
                            winXpLabel(
                              context,
                              Text(detail),
                              style: words,
                              color: lit || disabled
                                  ? ink
                                  : winXpStartDetailText(c),
                            ),
                          ],
                        ),
                ),
                start: gap * times,
              ),
            ),
            if (part == _Part.programs)
              winXpPadding(
                context,
                WinXpPaint(
                  size: (16 * times, 24 * times),
                  painter: (canvas) => canvas.surface(
                    winXpStartArrowLook(c),
                    area: (x: 0, y: 0, w: 16, h: 24),
                    times: times,
                  ),
                ),
                start: 12 * times,
                top: times,
              ),
          ],
        ),
        start: (start + inside) * times,
        end: (end + (part == _Part.places ? 12 : inside)) * times,
      ),
    );
  }
}

// A line between two groups, or with [isLast] the one over the row at the foot
// of the first column.
class _Line extends StatelessWidget {
  const _Line({
    required this.isPlaces,
    this.isLast = false,
    required this.times,
  });

  final bool isPlaces;
  final bool isLast;
  final int times;

  @override
  Widget build(BuildContext context) {
    final c = WinXpTheme.of(context).colors;
    return WinXpPaint(
      minSize: (0, (isLast ? 3 : 8) * times),
      painter: (canvas) => canvas.surface(
        isPlaces ? winXpStartPlacesLineLook(c) : winXpStartLineLook(c),
        area: (
          x: 0,
          y: (isLast ? 2 : 5) * times,
          w: canvas.width,
          h: isPlaces ? 2 : 1,
        ),
      ),
    );
  }
}

// The button before "Log Off", or before "Turn Off".
class _OffIcon extends StatelessWidget {
  const _OffIcon({required this.turnsOff});

  final bool turnsOff;

  @override
  Widget build(BuildContext context) {
    final c = WinXpTheme.of(context).colors;
    return WinXpPaint(
      size: (24, 24),
      painter: (canvas) =>
          canvas.surface(winXpStartOffLook(c, turnsOff: turnsOff)),
    );
  }
}
