import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show Image;
import 'dart:ui' show ImageFilter, TileMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show
        DragStartBehavior,
        GestureBinding,
        HorizontalDragGestureRecognizer,
        LongPressGestureRecognizer,
        PointerDeviceKind,
        TapGestureRecognizer,
        kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart'
    show
        CustomSemanticsAction,
        SemanticsBinding,
        SemanticsRole,
        SemanticsService;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart'
    show
        HardwareKeyboard,
        KeyDownEvent,
        KeyEvent,
        KeyUpEvent,
        LogicalKeyboardKey;
import 'package:flutter/rendering.dart' show RenderSliverMultiBoxAdaptor;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawFocusShown,
        RawHaptics,
        RawKeepClearEdge,
        RawListSelection,
        RawListSelectionItem,
        RawLoop,
        RawMotion,
        RawPageItem,
        RawPageWindow,
        RawPressAction,
        RawScrollPadding,
        RawSwipeAction,
        RawSwipeActionDetails,
        RawSwipeActions,
        RawSwipeActionsController,
        RawTapTargets,
        RawToasterKeepClear,
        RawValueHandle,
        RawValueSemantics,
        RawWidgetsLocalizations,
        rawFocusInView;

import 'app.dart' show GlassPageRoute, MacReturn, iosPull, markRefreshed;
import 'badge_said.dart';
import 'bar.dart';
import 'beside.dart';
import 'built_in_words.dart';
import 'desk_menu.dart' show DeskMenu;
import 'float.dart' show GlassContextMenu, MenuChevron;
import 'glass.dart';
import 'ground.dart';
import 'change.dart' show ColumnGlass, GlassFromBar, GlassPanel;
import 'cut_words.dart' show CutWords;
import 'dim.dart';
import 'enter.dart' show hearKeys;
import 'faint.dart' show Strength;
import 'fold_section.dart';
import 'button.dart' show GlassButton;
import 'choice.dart' show GlassChoice;
import 'line.dart';
import 'menu.dart' show GlassMenu;
import 'card_shape.dart';
import 'hover.dart' show hoverShown;
import 'laws.dart' show GlassKind;
import 'lists.dart'
    show FoldChevron, GlassList, GlassListRow, GlassListSection, RowHeld;
import 'on_glass.dart';
import 'menu_item.dart';
import 'menu_panels.dart' show wideMenus;
import 'press_reach.dart' show RowTap;
import 'ring.dart';
import 'row_exit.dart';
import 'row_picture.dart';
import 'run.dart';
import 'sheet.dart';
import 'sizes.dart';
import 'soft.dart';
import 'tone.dart';
import 'tones.dart';
import 'traversal.dart';
import 'type.dart' show inSystemFont;
import 'under_keyboard.dart';
import 'unfold.dart' show UnfoldColumn;
import 'web_focus.dart';
import 'squircle.dart';
import 'whole_glass.dart';
import 'window_active.dart' show calmAt, calmChosen;

// Apple's swipe actions: capsules 60 wide and up to 50 high, 10 apart and 10 from the row's edge, at least 4 from its top and foot, with
// their names 4 under them in 13-point grey. Where 50 is high enough they are circles.
const _wide = 60.0, _tallest = 50.0, _gap = 10.0, _edge = 4.0, _nameGap = 4.0;

// On a row that leaves less than 32 for the capsule over a name, as one of 59 does, the name follows the icon in white: every capsule as
// wide as the widest name needs with 14 on either side, or, where that is more than 98, each as wide as its own needs with 11.5.
const _lowest = 32.0,
    _even = 98.0,
    _loose = 14.0,
    _tight = 11.5,
    _icon = 20.0,
    _smallIcon = 15.5,
    _iconGap = 4.0;

// Capsules that would leave less than this of the row have no names.
const _rowLeft = 40.0;

// An action's name: 13 points, growing with the reader's text up to 17.
const _nameSize = 13.0, _nameLine = 15.67, _nameGrows = 1.3;

TextStyle _nameStyle(Color? color) => TextStyle(
  fontSize: _nameSize,
  height: _nameLine / _nameSize,
  leadingDistribution: TextLeadingDistribution.even,
  color: color,
  decoration: TextDecoration.none,
);

TextScaler _nameScaler(BuildContext context) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _nameGrows);

double _nameWidth(BuildContext context, String name) {
  var style = DefaultTextStyle.of(context).style.merge(_nameStyle(null));
  if (MediaQuery.boldTextOf(context)) {
    style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  final painter = TextPainter(
    text: TextSpan(text: name, style: style),
    textDirection: Directionality.of(context),
    textScaler: _nameScaler(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

enum _NamePlace { under, after, none }

// The room a row's actions take, and where their names are.
class _ActionsFit {
  const _ActionsFit._(this.wide, this.tall, this.names);

  factory _ActionsFit(
    BuildContext context,
    List<GlassSwipeAction> actions,
    Size? row,
  ) {
    final n = actions.length;
    List<double> all(double wide) => List.filled(n, wide);
    // Of a row that hasn't been swiped yet, nothing shows.
    if (row == null) return _ActionsFit._(all(_wide), 0, _NamePlace.none);
    final names = [for (final a in actions) _nameWidth(context, a.label)],
        widest = names.fold(0.0, math.max),
        most = row.width - _rowLeft - _gap * (n + 1);
    final over =
        row.height -
        2 * _edge -
        _nameGap -
        _nameScaler(context).scale(_nameSize) * _nameLine / _nameSize;
    if (over >= _lowest) {
      final tall = math.min(over, _tallest),
          least = tall < _tallest ? _wide : _tallest;
      final wide = math.max(least, math.min(widest, most / n));
      return _ActionsFit._(all(wide), tall, _NamePlace.under);
    }
    final tall = math.min(row.height - 2 * _edge, _tallest),
        icon = _smallIconSize(context) + _iconGap,
        tight = icon + 2 * _tight;
    final wide = widest + tight <= _even
        ? all(math.min(widest + icon + 2 * _loose, _even))
        : [for (final name in names) name + tight];
    return wide.fold(0.0, (a, b) => a + b) <= most
        ? _ActionsFit._(wide, tall, _NamePlace.after)
        : _ActionsFit._(all(_wide), tall, _NamePlace.none);
  }

  // The icon before a name grows with the reader's text up to the first accessibility size.
  static double _smallIconSize(BuildContext context) =>
      _smallIcon *
      math.min(MediaQuery.textScalerOf(context).scale(17) / 17, 28 / 17);

  // Each action's width, from the row's edge inwards, and the height they share.
  final List<double> wide;
  final double tall;
  final _NamePlace names;

  // How wide the actions from [i] on are, each with the gap before it.
  double from(int i) =>
      wide.skip(i).fold(0.0, (sum, wide) => sum + _gap + wide);

  // Where action [i] starts, from the row's edge.
  double near(int i) => from(0) - from(i) + _gap;

  // The width the strip gives each of them.
  double get extent => (from(0) + _gap) / math.max(wide.length, 1);
}

// The row turns into a grey card while it is off its rest, its corners rounding as it comes.
const _round = 26.0, _cardTime = Duration(milliseconds: 250);
// As the row closes its grey goes with it (closed by a tap on another row: from 60 ms after the tap, fast and then slow, gone by
// 0.45 s; Cubic(0, 0, .2, 1) over .39 s fits it to .011), not once the actions have gone a second later.
const _cardOut = Duration(milliseconds: 450);
const _cardOutCurve = Interval(60 / 450, 1, curve: Cubic(0, 0, .2, 1));

// Each action grows as the card uncovers it, from nothing as the card's edge passes its middle to full as it passes the gap after it, a
// little behind (the slow swipe: Flag 7.7 points wide 123 out, 39.7 at 146, 60 at 167; held 55 out, Delete stays 22.6 across). Let go to
// open, and they all grow the rest of the way together on one spring (6.21 to 6.47: Delete from 22.6, Flag and More from under the card,
// all 60 wide after .25 s); as the row closes they shrink together, fading over .2 s (8.67 to 8.87).
final _follow = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 1500,
  ratio: 1,
);
final _joint = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 225,
  ratio: .8,
);
const _fadeOut = Duration(milliseconds: 200);

// Pressed, a capsule is paler at once (254, 54, 59 to 250, 100, 104, a fifth and more of the way to white) and its icon as much fainter (white
// to 253, 219, 217); let go, both come back over .235 s, slow at both ends (.23, .21, .17, .12, .07, .03 of white at 0, 50, 81, 115, 148,
// 183 ms).
const _paler = .23, _pressOut = Duration(milliseconds: 235);

// Delete tapped, the actions between it and the row, or it itself with one at the edge, go out with the row and fade as they go, to a
// quarter (a grey one 1, .77, .58, .49, .37 of itself with .1, .34, .59, .76, .87 of the row gone); the names under them are gone before
// half of the row is.
const _fades = .74, _nameGoneBy = .4;

// The row slides on a spring without overshoot (165 points in, settled .45 s later, and likewise twice more): ω0 13.5.
const _slide = RawMotion.spring(dampingRatio: 1, stiffness: 182);
const _opens = 30.0;

// A full swipe of a destructive action sends the card off at once: the last 110 points in .05 s, whatever the finger's speed at the end.
// ui_core's row leaves on its own spring at the finger's speed, so while such a swipe is armed the row's spring is this one.
const _leave = RawMotion.spring(dampingRatio: 1, stiffness: 8000);

// Its action runs as the card goes out of sight (the last of the card at 28.887, the rows beneath moving at 28.913), not when the
// spring has settled to a thousandth of a point, a tenth of a second later: once less than a point of the card shows.
const _outOfSight = 1.0;

const _cardTones = Tones(
  Color(0xFFE5E5EA),
  Color(0xFF2C2C2E),
  Color(0xFFD8D8DC),
  Color(0xFF242426),
);
const _grey = Tones(
  Color(0xFFC7C7CC),
  Color(0xFF48484A),
  Color(0xFFAEAEB2),
  Color(0xFF545456),
);
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);
const _name = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

/// An action behind a [GlassSwipeRow]: a capsule of [color] with [icon] on it in white and [label] under it, as iOS shows a swipe action.
///
/// ```dart
/// GlassSwipeAction(label: 'Archive', icon: const Icon(Symbols.archive), color: const Color(0xFF8E8E93), onPressed: () => archive(message))
/// ```
@immutable
class GlassSwipeAction {
  /// An action named [label] that runs [onPressed].
  const GlassSwipeAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.isDestructiveAction = false,
  });

  /// Its name, under the capsule; a screen reader offers it on the row.
  final String label;

  /// The symbol on the capsule, mostly an [Icon]: white, 20 points on a capsule of the usual size.
  final Widget icon;

  /// What it does. The row closes as it runs, unless a [isDestructiveAction] action takes it out of its list; a full swipe runs the action at the
  /// row's edge.
  final VoidCallback onPressed;

  /// The capsule's colour. Null: the system's red for a destructive action and its grey for the others, light, dark and with more contrast.
  final Color? color;

  /// Whether it deletes or does something else that cannot be undone: red when [color] is null, and a full swipe slides the row away
  /// before it runs. Tapped in a [GlassListSection] that takes the row out, it lets the row slide out and the action at the edge
  /// grow over it as the rows after it move up.
  final bool isDestructiveAction;
}

/// A row of a list with actions behind it, as iOS's swipe actions: a swipe toward the start shows [endActions], one toward the end
/// [startActions], the first at the row's edge.
///
/// As the row leaves its rest it turns into a grey card with round corners, and each action pops in as the card uncovers it; let go once
/// the action at the edge shows and the row stays open, its actions 10 points apart. Pulled on past them, the action at the edge stretches
/// after the card and the others fade to half; pulled on past a little more than half of the row, letting go runs it ([fullSwipe]). A tap on the
/// open row closes it, as do scrolling and opening another row of the list; so does a tap on another row of the list, which does nothing
/// else. In a `RawListSelectionItem` of ui_core whose list is edited there is no swipe.
///
/// A screen reader gets the actions on the row; the arrow keys open a side and Escape closes it, as [RawSwipeActions] does.
///
/// ```dart
/// GlassSwipeRow(
///   endActions: [
///     GlassSwipeAction(label: 'Delete', icon: const Icon(Symbols.delete), isDestructiveAction: true, onPressed: () => remove(message)),
///     GlassSwipeAction(label: 'Flag', icon: const Icon(Symbols.flag), color: const Color(0xFFFF8D28), onPressed: () => flag(message)),
///   ],
///   child: MessageRow(message),
/// )
/// ```
class GlassSwipeRow extends StatefulWidget {
  /// A row of [child] with actions.
  const GlassSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.controller,
    this.onOpenChanged,
    this.onSwipeChanged,
    this.brightness,
  });

  /// The row's content, which slides aside on its card.
  final Widget child;

  /// The actions a swipe toward the end shows, the first at the edge.
  final List<GlassSwipeAction> startActions;

  /// The actions a swipe toward the start shows, the first at the edge.
  final List<GlassSwipeAction> endActions;

  /// Whether a swipe across most of the row runs the action at its edge, as SwiftUI's `allowsFullSwipe`: from .54 of its width on, or from a little
  /// past the actions where several take more than that. With a Mac's sizes ([GlassDevice]) from three quarters on.
  final bool fullSwipe;

  /// Opens and closes it from outside.
  final RawSwipeActionsController? controller;

  /// Called when a side opens and when the row closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Called with true when the row turns into its card and with false when it is back at rest: a list of your own hides the lines beside it
  /// meanwhile, as a [GlassListSection] does itself.
  final ValueChanged<bool>? onSwipeChanged;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassSwipeRow> createState() => _GlassSwipeRowState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<String>('startActions', [
          for (final a in startActions) a.label,
        ], defaultValue: const <String>[]),
      )
      ..add(
        IterableProperty<String>('endActions', [
          for (final a in endActions) a.label,
        ], defaultValue: const <String>[]),
      )
      ..add(
        FlagProperty(
          'fullSwipe',
          value: fullSwipe,
          ifFalse: 'no full swipe',
          defaultValue: true,
        ),
      )
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      );
  }
}

// The open row of each list: while one is open, a finger that comes down on another row of the list closes it. As a tap it does nothing else, as
// on iPhone, where the tap that closes an open row doesn't open the row it lands on (the next tap does); as a swipe it opens that row.
final Expando<_OpenRow> _openRows = Expando('GlassSwipeRow open rows');

// A list can't say when it goes, so this goes with the last of its rows.
class _OpenRow extends ValueNotifier<_GlassSwipeRowState?> {
  _OpenRow(this._list) : super(null);

  final ScrollableState _list;
  int _rows = 0;

  void come() => _rows++;

  // The other rows are told after the frame: none of them can be built again while this one is moved or taken down.
  void leave(_GlassSwipeRowState row) {
    _rows--;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_rows > 0) {
        if (value == row) value = null;
        return;
      }
      if (_openRows[_list] != this) return;
      _openRows[_list] = null;
      dispose();
    });
  }
}

class _GlassSwipeRowState extends State<GlassSwipeRow>
    with SingleTickerProviderStateMixin {
  late final _card = AnimationController(
    vsync: this,
    duration: _cardTime,
    reverseDuration: _cardOut,
  );
  late final _own = RawSwipeActionsController();
  RawSwipeActionsController get _controller => widget.controller ?? _own;
  _OpenRow? _list;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Seen on Apple's: while a list is edited its rows answer no swipe. One that is open closes.
    _edited = RawListSelectionItem.maybeOf(context)?.editing ?? false;
    if (_edited && _open) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && _edited && _open) _controller.close();
      });
    }
    final list = Scrollable.maybeOf(context);
    final group = list == null ? null : (_openRows[list] ??= _OpenRow(list));
    if (group == _list) return;
    _list?.leave(this);
    _list = group?..come();
  }

  // Another row of the list is open.
  bool get _other => _list?.value != null && _list!.value != this;

  late bool _start = widget.endActions.isEmpty;
  Offset? _down;
  int _out = 0; // actions built: the row is off its rest
  RowExitNote? _note;
  bool _closing = false,
      _held = false,
      _open = false,
      _leaving = false,
      _let = false,
      _swept = false,
      _staying = false,
      _two = false,
      _edited = false;
  int? _tapped; // which of the side's actions takes the row out

  // The row's size as of its last swipe: what the actions have room for.
  Size? _row;

  void _measure() {
    final size = context.size;
    if (size != _row) setState(() => _row = size);
  }

  List<GlassSwipeAction> _of(bool start) =>
      start ? widget.startActions : widget.endActions;

  late _ActionsFit _fit;

  // Whether the start's actions are the ones a swipe shows.
  bool get _side => _of(_start).isEmpty ? !_start : _start;

  @override
  void dispose() {
    _list?.leave(this);
    _card.dispose();
    _own.dispose();
    super.dispose();
  }

  void _take() {
    if (_other) _list!.value!._controller.close();
    setState(() {
      _held = true;
      _closing = false;
      _note?.closing = false;
      _let = false;
      _swept = false;
    });
    _measure();
  }

  // Two fingers on a trackpad: the row hears nothing of them but this.
  void _swiping(bool on) {
    if (on && !_held) {
      _down = null;
      _two = true;
      _take();
    } else if (!on && _two) {
      _two = false;
      _lift(true);
    }
  }

  // The side a finger takes the row to is known from its first move, before the row has gone far: each side opens as far as its own
  // actions need.
  void _lift(bool let) {
    if (!mounted) return;
    setState(() {
      _held = false;
      if (let) _let = true;
    });
  }

  void _moved(PointerMoveEvent event) {
    final down = _down;
    if (down == null || _out > 0) return;
    final dx = event.position.dx - down.dx;
    if (dx.abs() < 1) return;
    final start = (dx > 0) != (Directionality.of(context) == TextDirection.rtl);
    if (start != _start && _of(start).isNotEmpty) {
      setState(() => _start = start);
    }
  }

  // The keyboard opens a side by itself: the side's own width comes a frame later, and the row goes on to it.
  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _out > 0) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl,
        key = event.logicalKey;
    final start = switch (key) {
      LogicalKeyboardKey.arrowLeft => rtl,
      LogicalKeyboardKey.arrowRight => !rtl,
      _ => null,
    };
    if (start == null || start == _start || _of(start).isEmpty) {
      return KeyEventResult.ignored;
    }
    setState(() => _start = start);
    _measure();
    SchedulerBinding.instance.addPostFrameCallback((_) => _openOut(start));
    return KeyEventResult.ignored;
  }

  void _openOut(bool start) {
    if (!mounted) return;
    start ? _controller.openStartActions() : _controller.openEndActions();
  }

  // Armed or not, known as the actions build: the spring changes after the frame.
  void _arming(bool leaving) {
    if (leaving == _leaving) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _leaving != leaving) setState(() => _leaving = leaving);
    });
  }

  // A destructive full swipe's action runs once, whichever comes first: the card out of sight, or ui_core's spring settled.
  void _sweep(GlassSwipeAction action) {
    if (_swept) return;
    _swept = true;
    RowExit.swiped(context);
    action.onPressed();
  }

  // A destructive action tapped: its row goes as after a full swipe, covered and not faded, and the action grows over the whole of it
  // meanwhile (Apple's, on the spring the rows after it move up on). The row was told to close just before: it stays open for that, and
  // closes after all if its section doesn't take it out.
  void _destroy(GlassSwipeAction action) {
    _tapped = _of(_side).indexOf(action);
    RowExit.swiped(context);
    action.onPressed();
    if (!mounted || _note == null) return;
    _stay();
    _unlessTaken();
  }

  void _stay() {
    _staying = true;
    _note?.closing = false;
    setState(() => _closing = false);
    _openOut(_start);
  }

  void _unlessTaken() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_staying || _note?.gone != null) return;
      _controller.close();
      _staying = false;
    });
  }

  // How much of the row is gone since its section takes it out after a tap, from 0 to 1.
  double get _taken => _swept ? 0 : _note?.gone ?? 0;

  void _noted() {
    final gone = _note?.gone;
    if (gone == null) {
      // Put back before it was gone.
      if (_staying) _unlessTaken();
    } else if (gone > 0 && !_swept) {
      // Taken out only some time after the tap, the row is on its way back by now.
      _staying ? setState(() {}) : _stay();
    }
  }

  // Looked at after the frame, when the row's width is known; only once the finger has let go (a drag cancelled leaves the row where it is).
  void _gone(GlassSwipeAction action, double open) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_let || !_leaving) return;
      if (open >= (context.size?.width ?? double.infinity) - _outOfSight) {
        _sweep(action);
      }
    });
  }

  void _came(bool start) {
    if (_out++ > 0) return;
    final left = start == (Directionality.of(context) == TextDirection.rtl);
    _note = RowExit.of(context)
      ?..aside = left ? AxisDirection.left : AxisDirection.right
      ..addListener(_noted);
    _card.forward();
    _tell(true);
    // Opened by its controller, the row goes on to where its actions need it, known once they are measured. Two fingers don't say to which
    // side they set off.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _held && !_two) return;
      final before = _fit.extent;
      setState(() => _start = start);
      _measure();
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (_open && !_held && _fit.extent != before) _openOut(start);
      });
    });
  }

  void _went() {
    if (--_out > 0) return;
    // The actions go once the frame is painted; the card closes in the next.
    final note = _note?..removeListener(_noted);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_out == 0) note?.aside = null;
      // Once closed it answers no swipe while its list is edited.
      if (mounted && _edited) setState(() {});
    });
    if (!mounted) return;
    _closing = false;
    _open = false;
    _leaving = false;
    _staying = false;
    _tapped = null;
    _card.reverse();
    _tell(false);
  }

  // Said after the frame: the actions come and go while the list builds.
  void _tell(bool swiped) {
    final tell = widget.onSwipeChanged;
    if (tell == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) tell(swiped);
    });
  }

  // From which share of its width on a pulled row runs its first action: Apple's .54, let go at rest. Ours are 40 points past where its actions
  // stand, up to three quarters, where there are many, and three quarters with a Mac's sizes, where it isn't measured.
  double _full(_ActionsFit fit, {required bool mac}) {
    final width = _row?.width ?? 0;
    if (mac || width == 0) return .75;
    return math.max(.54, math.min((fit.from(0) + _gap + 40) / width, .75));
  }

  @override
  Widget build(BuildContext context) {
    final fit = _fit = _ActionsFit(context, _of(_side), _row),
        extent = fit.extent,
        taken = _taken,
            // How far the row has gone on from its rest by then.
            further =
            taken * math.max((_row?.width ?? 0) - fit.from(0) - _gap, 0),
        calm = Moves.of(context) == Moves.none,
        still = _edited && !_open && !_closing;
    // Its side goes with it: the same action may be on both.
    RawSwipeAction raw(GlassSwipeAction a, bool start) => RawSwipeAction(
      label: a.label,
      onPressed: a.isDestructiveAction
          ? () => _leaving ? _sweep(a) : _destroy(a)
          : a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: (a, start),
    );
    return Listener(
      behavior: HitTestBehavior.translucent,
      // An app may take the row away under the finger, as a list that shows it is loading while it is pulled down.
      onPointerDown: (event) {
        _down = event.position;
        _take();
      },
      onPointerMove: (event) => mounted ? _moved(event) : null,
      onPointerUp: (_) => _lift(true),
      onPointerCancel: (_) => _lift(false),
      child: RawSwipeActions(
        controller: _controller,
        startActions: [
          if (!still)
            for (final a in widget.startActions) raw(a, true),
        ],
        endActions: [
          if (!still)
            for (final a in widget.endActions) raw(a, false),
        ],
        actionExtent: extent,
        fullSwipe: widget.fullSwipe,
        fullSwipeFraction: _full(fit, mac: macSizesAt(context)),
        // Let go 30 points out and the row opens (the finger still 35 points out; let go, it opened).
        openFraction: math.min(_opens / (fit.from(0) + _gap), 1.0),
        motion: _leaving ? _leave : _slide,
        underlap: further,
        onSwipingChanged: _swiping,
        onOpenChanged: (open) {
          final list = _list;
          if (open) {
            if (!_staying) list?.value = this;
          } else if (list?.value == this) {
            list!.value = null;
          }
          open ? _card.forward() : _card.reverse();
          setState(() {
            _open = open;
            if (!open) _closing = true;
          });
          _note?.closing = !open;
          if (!_staying) widget.onOpenChanged?.call(open);
        },
        actionBuilder: (context, action, details) {
          final (glass, start) = action.data! as (GlassSwipeAction, bool);
          if (details.index == 0) {
            _arming(details.armed && glass.isDestructiveAction);
            if (details.armed && glass.isDestructiveAction && _let) {
              _gone(glass, details.reveal * details.count * extent);
            }
          }
          return _Action(
            row: this,
            action: glass,
            start: start,
            details: details,
            // A controller may open the side the last swipe didn't.
            fit: start == _side ? fit : _ActionsFit(context, _of(start), _row),
            calm: calm,
            closing: _closing,
            settling: _open && !_held,
            tapped: details.index == _tapped,
            taken: taken,
            further: further,
          );
        },
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _key,
          child: Transform.translate(
            offset: Offset(
              _note?.aside == AxisDirection.left ? -further : further,
              0,
            ),
            child: _Card(
              card: _card,
              brightness: widget.brightness,
              child: ValueListenableBuilder(
                valueListenable: _list ?? const AlwaysStoppedAnimation(null),
                builder: (context, _, row) =>
                    IgnorePointer(ignoring: _other, child: row),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The row's content on its grey card. In a list section the card starts as the part of the section's own card the row stands on, which that
// one leaves out meanwhile.
class _Card extends StatelessWidget {
  const _Card({
    required this.card,
    required this.brightness,
    required this.child,
  });

  final Animation<double> card;
  final Brightness? brightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final note = RowExit.of(context), ground = RowExit.groundOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => CustomPaint(
        painter: _CardPainter(
          card,
          _cardTones.at(dark, strong),
          note,
          ground,
          Directionality.of(context),
        ),
        child: child,
      ),
    );
  }
}

class _CardPainter extends CustomPainter {
  _CardPainter(this.card, this.color, this.note, this.ground, this.way)
    : super(repaint: Listenable.merge([card, note]));

  final Animation<double> card;
  final Color color;
  final RowExitNote? note;
  final RowGround? ground;
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) {
    final t = card.status == AnimationStatus.reverse
        ? 1 - _cardOutCurve.transform(1 - card.value)
        : Curves.easeOut.transform(card.value);
    final ground = note?.aside == null ? null : this.ground;
    if (t == 0 && ground == null) return;
    Radius corner(double own) => Radius.circular(own + (_round - own) * t);
    CardShape.border(
      BorderRadius.vertical(
        top: corner(ground?.top ?? 0),
        bottom: corner(ground?.bottom ?? 0),
      ),
    ).paintInterior(
      canvas,
      Offset.zero & size,
      Paint()
        ..color = ground == null
            ? color.withValues(alpha: color.a * t)
            : Color.lerp(ground.color, color, t)!,
      textDirection: way,
    );
  }

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.card != card ||
      old.color != color ||
      old.note != note ||
      old.ground != ground ||
      old.way != way;
}

// One action, drawn where Apple's is: the strip's slots share its width, so each finds its own place from the way the row has gone.
class _Action extends StatefulWidget {
  const _Action({
    required this.row,
    required this.action,
    required this.start,
    required this.details,
    required this.fit,
    required this.calm,
    required this.closing,
    required this.settling,
    required this.tapped,
    required this.taken,
    required this.further,
  });

  final _GlassSwipeRowState row;
  final GlassSwipeAction action;
  final bool start; // whether it is one of the start's
  final RawSwipeActionDetails details;
  final _ActionsFit fit;
  // closing: the open row is going back; settling: let go, it is going to its rest or is there.
  final bool calm, closing, settling;
  // tapped: it takes the row out. How much of the row is gone by it, and how far the row has gone on from where ui_core has it.
  final bool tapped;
  final double taken, further;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> with TickerProviderStateMixin {
  late final _size = AnimationController.unbounded(vsync: this);
  late final _clear = AnimationController(
    vsync: this,
    value: 1,
    duration: _fadeOut,
  );
  late final _past = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 150),
  );
  late final _press = AnimationController(vsync: this, duration: _pressOut);
  double? _goal;
  // How far the card has uncovered it, from 0 to 1, unsprung.
  double _uncovered = 0;
  bool _jointly = false, _gone = false, _dim = false, _ran = false;

  double get _rest => widget.details.count * widget.fit.extent;
  double get _x => widget.details.reveal * _rest + widget.further;

  @override
  void initState() {
    super.initState();
    widget.row._came(widget.start);
    _update();
  }

  @override
  void didUpdateWidget(_Action oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void dispose() {
    widget.row._went();
    _size.dispose();
    _clear.dispose();
    _past.dispose();
    _press.dispose();
    super.dispose();
  }

  void _update() {
    final w = widget,
        i = w.details.index,
        half = w.fit.wide[i] / 2,
        jointly = w.closing || w.settling;
    _uncovered = ((_x - w.fit.near(i) - half) / (half + _gap)).clamp(0.0, 1.0);
    final goal = w.closing ? 0.0 : (w.settling ? 1.0 : _uncovered);
    if (goal != _goal || jointly != _jointly) {
      _goal = goal;
      _jointly = jointly;
      if (w.calm) {
        _size.value = goal;
      } else if (_size.value != goal || _size.velocity != 0) {
        _size.animateWith(
          SpringSimulation(
            jointly ? _joint : _follow,
            _size.value,
            goal,
            _size.velocity,
          ),
        );
      }
    }
    if (w.closing != _gone) {
      _gone = w.closing;
      if (!_gone || w.calm) {
        _clear.value = _gone ? 0 : 1;
      } else {
        _clear.animateTo(0);
      }
    }
    // Pulled past its rest the row is about to run the edge action: the others fade to half.
    final dim = i > 0 && _x - w.further > _rest + .5;
    if (dim != _dim) {
      _dim = dim;
      if (w.calm) {
        _past.value = dim ? .5 : 1;
      } else {
        _past.animateTo(dim ? .5 : 1, curve: Curves.easeOut);
      }
    }
    // The tap that takes the row out lets go of it at once, however short it was.
    final pressed = w.details.states.contains(WidgetState.pressed) && !w.tapped;
    if (pressed || w.tapped && !_ran) _press.value = 1;
    _ran = w.tapped;
    if (!pressed && _press.value == 1) {
      w.calm
          ? _press.value = 0
          : _press.animateBack(0, curve: Curves.easeInOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.details, i = d.index, x = _x, fit = widget.fit;
    // Where the capsule lies, counted from the strip's outer edge: at its rest place until the row has opened, then after the card, the
    // action at the edge stretching between them (10 and 80 after the card, the edge action from 150 after it to 10 short of the edge).
    final double near, far;
    if (x <= _rest) {
      near = fit.near(i);
      far = near + fit.wide[i];
    } else if (i == 0) {
      near = _gap;
      far = x - _gap - fit.from(1);
    } else {
      far = x - _gap - fit.from(i + 1);
      near = far - fit.wide[i];
    }
    final outer = Directionality.of(context) == TextDirection.rtl,
        way = Directionality.of(widget.row.context);
    return LayoutBuilder(
      builder: (context, box) {
        // The slots share the strip: the first at the edge, the rest as wide as each other.
        final at = i == 0
            ? 0.0
            : d.reveal * _rest - (d.count - i) * (box.maxWidth - d.underlap);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              left: outer ? null : near - at,
              right: outer ? near - at : null,
              width: far - near,
              child: Directionality(
                textDirection: way,
                child: TonesChange(
                  brightness: widget.row.widget.brightness,
                  builder: (context, dark, strong) => AnimatedBuilder(
                    animation: Listenable.merge([_size, _clear, _past, _press]),
                    builder: (context, _) => _drawn(
                      context,
                      dark,
                      strong,
                      far - near,
                      outer ? Alignment.centerLeft : Alignment.centerRight,
                      d.states.contains(WidgetState.focused),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _drawn(
    BuildContext context,
    double dark,
    double strong,
    double span,
    Alignment card,
    bool focused,
  ) {
    // Small, it is the whole capsule and its name made small, and as faint as the card has uncovered it: its size springs after, so a
    // quick swipe shows it small and already strong (12 points wide at .68 of its red, 23 at .92), a slow one small and faint (22.7
    // by 16 points, 39 %). Let go, they all come up together; closing, they shrink and fade on their own.
    final s = math.max(_size.value, 0.0),
        shown = widget.settling || widget.closing ? 1.0 : _uncovered;
    // While one of them takes the row out, those that go with the row fade.
    final kept = widget.details.index == 0 ? 1.0 : 1 - _fades * widget.taken;
    final clear = s == 0
        ? 0.0
        : (shown * _clear.value * _past.value * kept).clamp(0.0, 1.0);
    if (s == 0 || clear == 0) return const SizedBox.shrink();
    final a = widget.action;
    final color = Color.lerp(
      a.color ?? (a.isDestructiveAction ? _red : _grey).at(dark, strong),
      const Color(0xFFFFFFFF),
      _paler * _press.value,
    )!;
    const white = Color(0xFFFFFFFF);
    final fit = widget.fit, after = fit.names == _NamePlace.after;
    Widget name(Color ink) => Text(
      a.label,
      textScaler: _nameScaler(context),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: _nameStyle(ink),
    );
    final icon = IconTheme.merge(
      data: IconThemeData(
        size: after ? _ActionsFit._smallIconSize(context) : _icon,
        color: white,
        opacity: 1 - _paler * _press.value,
      ),
      child: a.icon,
    );
    final under = _name.at(dark, strong);
    final capsule = Ring(
      shown: focused,
      child: SizedBox(
        width: span,
        height: fit.tall,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: color,
            shape: const StadiumBorder(),
          ),
          // On an action that grows over the row its icon and name stay as far from the row as they were.
          child: Align(
            alignment: widget.tapped ? card : Alignment.center,
            child: SizedBox(
              width: fit.wide[widget.details.index],
              child: Center(
                child: after
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: _iconGap,
                        children: [
                          icon,
                          Flexible(child: name(white)),
                        ],
                      )
                    : icon,
              ),
            ),
          ),
        ),
      ),
    );
    return Center(
      child: Opacity(
        opacity: clear,
        child: Transform.scale(
          scale: s,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: _nameGap,
            children: [
              capsule,
              if (fit.names == _NamePlace.under)
                SizedBox(
                  width: span,
                  child: name(
                    under.withValues(
                      alpha:
                          under.a * math.max(1 - widget.taken / _nameGoneBy, 0),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Apple's page dots: dots of 8 points, 17.67 apart, in a capsule 25.67 tall with 10 on either side, and 18 apart and 26 tall on an iPad,
// whose points have two pixels: up to the next whole one; at most eight at a time, the outer two shrinking to 6 and 3.67 where more pages lie
// beyond them.
double _pitchOn(double density) => (17.6 * density).ceilToDouble() / density;
double _tallOn(double density) => (25.6 * density).ceilToDouble() / density;
const _dot = 8.0, _side = 10.0, _most = 8, _small = 11 / 3, _smaller = 6.0;

// Off the platter the dots are white at .45 (141, 166, 235 over 47, 93, 219), the current one white; on it, black at .25 in light (121, 140,
// 191 over 162, 186, 255) and white at .25 in dark (93, 113, 165 over 41, 63, 134).
const _offPlatter = Color(0x73FFFFFF),
    _onLight = Color(0x40000000),
    _onDark = Color(0x40FFFFFF),
    _current = Color(0xFFFFFFFF);

// The platter is no glass: a flat capsule of the page behind, blurred to an even tone, a little more saturated, and lifted to light or
// pressed to dark. White under it shows 245 in light and 125 in dark; 47, 93, 219 shows 161, 186, 255 and 41, 63, 134.
const _blur = 10.0, _saturation = 1.3;
const _lift = (light: (base: 147.0, keep: .39), dark: (base: 24.0, keep: .40));

// Held .15 s or dragged, the dots scrub and the platter comes in .1 s, the dots taking their colours on it at once (63.73 to 63.83); let go,
// it leaves faster, quickest at first: under the platter's end the page reads 120, 83, 62, 51 a frame apart from 156 (65.582 to 65.63), the
// square of the time left over 60 ms. The dot that stops being current fades in .12 s after a tap (61.99) and .35 s while scrubbing (67.98).
const _holdToScrub = Duration(milliseconds: 150),
    _platterTime = Duration(milliseconds: 100),
    _platterLeaves = Duration(milliseconds: 60);
const _tapFade = Duration(milliseconds: 120),
    _scrubFade = Duration(milliseconds: 350);

// The row of dots moves a place at a time to keep the current one off its outer two (page 12 of 30 is sixth of eight).
final _shift = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 300,
  ratio: 1,
);

/// When [GlassPageDots] shows the platter behind its dots.
enum GlassPageDotsBackground {
  /// While a finger holds or scrubs the dots.
  automatic,

  /// Always: for dots over a page that does not set them off well.
  prominent,

  /// Never.
  minimal,
}

/// A row of dots, one for each page, that shows which page is current: iOS's page control.
///
/// A tap on either side of the current dot turns one page that way; held or dragged, the dots scrub, one page for each dot the finger
/// passes. Each page change calls [onChanged]; the dots show [index], so set it there. With more than eight pages, eight dots show at a time
/// and move along as the pages turn.
///
/// The dots are white, made for a photo or a coloured page; [color] and [currentColor] change them.
///
/// ```dart
/// GlassPageDots(count: photos.length, index: page, onChanged: (page) => controller.animateToPage(page, duration: duration, curve: curve))
/// ```
class GlassPageDots extends StatefulWidget {
  /// Dots for [count] pages, [index] the current one.
  const GlassPageDots({
    super.key,
    required this.count,
    required this.index,
    this.onChanged,
    this.background = GlassPageDotsBackground.automatic,
    this.color,
    this.currentColor,
    this.brightness,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(count >= 0),
       assert(index >= 0 && (index < count || count == 0));

  /// How many pages there are.
  final int count;

  /// The current page, from 0.
  final int index;

  /// Called with the page a finger or a key turns to; the dots only show pages when null.
  final ValueChanged<int>? onChanged;

  /// When the platter behind the dots shows.
  final GlassPageDotsBackground background;

  /// The colour of the dots of the other pages. Null: white at .45, or on the platter black at .25 in light and white at .25 in dark.
  final Color? color;

  /// The colour of the current page's dot; white when null.
  final Color? currentColor;

  /// Light or dark, for the platter; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls the dots, which it reads as their position ("2 of 5") and can turn up and down.
  final String? semanticLabel;

  /// Its focus; the arrow keys turn the pages while it has it.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  State<GlassPageDots> createState() => _GlassPageDotsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('index', index))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>(
          'onChanged',
          onChanged,
          ifNull: 'disabled',
        ),
      )
      ..add(
        EnumProperty<GlassPageDotsBackground>(
          'background',
          background,
          defaultValue: GlassPageDotsBackground.automatic,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('currentColor', currentColor, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _GlassPageDotsState extends State<GlassPageDots>
    with TickerProviderStateMixin {
  late final _platter = AnimationController(
    vsync: this,
    duration: _platterTime,
    reverseDuration: _platterLeaves,
  );
  late final _platterShown = CurvedAnimation(
    parent: _platter,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInQuad,
  );
  late final _row = AnimationController.unbounded(vsync: this);
  late int _first = _firstFor(widget.index, null);
  bool _scrubbing = false, _focused = false;
  int _from = 0;
  double _travel = 0, _held = 0;
  double _pitch = _pitchOn(3), _tall = _tallOn(3);
  Duration _fade = _tapFade;

  bool get _on => widget.onChanged != null && widget.count > 1;

  int get _shown => math.min(widget.count, _most);

  // The first page with a dot: the current page stays off the outer two dots unless it is the first or last two.
  int _firstFor(int page, int? first) {
    final most = math.max(0, widget.count - _most);
    var at = first ?? math.max(0, page - (_most - 3));
    if (page < at + 2) at = page - 2;
    if (page > at + _most - 3) at = page - (_most - 3);
    return at.clamp(0, most);
  }

  @override
  void initState() {
    super.initState();
    _row.value = _first.toDouble();
    if (widget.background == GlassPageDotsBackground.prominent) {
      _platter.value = 1;
    }
  }

  @override
  void didUpdateWidget(GlassPageDots old) {
    super.didUpdateWidget(old);
    final first = _firstFor(
      widget.index,
      widget.count == old.count ? _first : null,
    );
    if (first != _first) {
      _first = first;
      if (Moves.of(context) == Moves.none || widget.count != old.count) {
        _row.value = first.toDouble();
      } else {
        _row.animateWith(
          SpringSimulation(_shift, _row.value, first.toDouble(), _row.velocity),
        );
      }
    }
    _showPlatter();
  }

  @override
  void dispose() {
    _platterShown.dispose();
    _platter.dispose();
    _row.dispose();
    super.dispose();
  }

  void _showPlatter() {
    final shown = switch (widget.background) {
      GlassPageDotsBackground.prominent => true,
      GlassPageDotsBackground.minimal => false,
      GlassPageDotsBackground.automatic => _scrubbing,
    };
    if (Moves.of(context) == Moves.none) {
      _platter.value = shown ? 1 : 0;
    } else if (shown) {
      _platter.forward();
    } else {
      _platter.reverse();
    }
  }

  void _turn(int page, Duration fade) {
    final to = page.clamp(0, widget.count - 1);
    if (to == widget.index) return;
    _fade = fade;
    if (fade == _scrubFade) RawHaptics.of(context).selectionChanged?.call();
    widget.onChanged!(to);
  }

  bool get _rtl => Directionality.of(context) == TextDirection.rtl;

  void _tap(TapUpDetails details) {
    final box = context.findRenderObject()! as RenderBox,
        ahead = details.localPosition.dx >= box.size.width / 2;
    _turn(widget.index + (ahead != _rtl ? 1 : -1), _tapFade);
  }

  void _scrub(bool on) {
    if (on == _scrubbing) return;
    setState(() {
      _scrubbing = on;
      _from = widget.index;
      _travel = 0;
    });
    _showPlatter();
  }

  void _move(double dx) {
    _travel += _rtl ? -dx : dx;
    _turn(_from + (_travel / _pitch).round(), _scrubFade);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.count, words = RawWidgetsLocalizations.of(context);
    final density = MediaQuery.devicePixelRatioOf(context);
    _pitch = _pitchOn(density);
    _tall = _tallOn(density);
    final size = Size(_shown * _pitch + 2 * _side, _tall);
    Widget dots = TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) => AnimatedBuilder(
        animation: Listenable.merge([_platter, _row]),
        builder: (context, _) {
          final t = _platterShown.value,
              first = _row.value,
              on =
                  _scrubbing ||
                  widget.background == GlassPageDotsBackground.prominent;
          final other =
                  widget.color ??
                  (on ? Color.lerp(_onLight, _onDark, dark)! : _offPlatter),
              current = widget.currentColor ?? _current;
          final before = math.min(first, 1.0),
              after = math.min(math.max(0, n - _most) - first, 1.0);
          return Ring(
            shown: _focused,
            child: SizedBox.fromSize(
              size: size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (t > 0)
                    Positioned.fill(
                      child: _Platter(shown: t, dark: dark),
                    ),
                  for (
                    var page = first.floor() - 1;
                    page <= first.ceil() + _most;
                    page++
                  )
                    if (page >= 0 && page < n)
                      _placed(
                        page - first,
                        before,
                        after,
                        _Dot(
                          key: ValueKey(page),
                          current: page == widget.index,
                          fade: _fade,
                          other: other,
                          currentColor: current,
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
    dots = ExcludeSemantics(child: dots);
    if (_on) {
      dots = RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (r) => r.onTapUp = _tap,
              ),
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer(duration: _holdToScrub),
                (r) {
                  r.onLongPressStart = (_) {
                    _held = 0;
                    _scrub(true);
                  };
                  r.onLongPressMoveUpdate = (d) {
                    _move(d.offsetFromOrigin.dx - _held);
                    _held = d.offsetFromOrigin.dx;
                  };
                  r.onLongPressEnd = (_) => _scrub(false);
                  r.onLongPressCancel = () => _scrub(false);
                },
              ),
          HorizontalDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<
                HorizontalDragGestureRecognizer
              >(HorizontalDragGestureRecognizer.new, (r) {
                r.onStart = (_) => _scrub(true);
                r.onUpdate = (d) => _move(d.primaryDelta ?? 0);
                r.onEnd = (_) => _scrub(false);
                r.onCancel = () => _scrub(false);
              }),
        },
        child: dots,
      );
      // Its focus is a screen reader's too: on the web keys reach only what the reader's tree holds.
      dots = FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (on) => setState(() => _focused = on),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowLeft): _Turn(-1),
          SingleActivator(LogicalKeyboardKey.arrowRight): _Turn(1),
        },
        actions: {
          _Turn: CallbackAction<_Turn>(
            onInvoke: (turn) =>
                _turn(widget.index + (_rtl ? -turn.way : turn.way), _tapFade),
          ),
        },
        child: dots,
      );
    }
    return RawValueSemantics(
      container: true,
      label: widget.semanticLabel,
      value: n == 0 ? null : words.positionLabel(widget.index + 1, n),
      increasedValue: _on && widget.index < n - 1
          ? words.positionLabel(widget.index + 2, n)
          : null,
      decreasedValue: _on && widget.index > 0
          ? words.positionLabel(widget.index, n)
          : null,
      onIncrease: _on && widget.index < n - 1
          ? () => _turn(widget.index + 1, _tapFade)
          : null,
      onDecrease: _on && widget.index > 0
          ? () => _turn(widget.index - 1, _tapFade)
          : null,
      // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
      child: RepaintBoundary(child: dots),
    );
  }

  // A dot at [place] along the row (0 the first of eight), smaller near an end with more pages beyond it ([before], [after]: 0 to 1), and
  // nothing a place past it.
  Widget _placed(double place, double before, double after, Widget dot) {
    double end(double q) => q <= -1
        ? 0
        : (q < 0
              ? _small * (q + 1)
              : (q < 1
                    ? _small + (_smaller - _small) * q
                    : (q < 2 ? _smaller + (_dot - _smaller) * (q - 1) : _dot)));
    final d = math.min(
      _dot + (end(place) - _dot) * before,
      _dot + (end(_shown - 1 - place) - _dot) * after,
    );
    return PositionedDirectional(
      start: _side + place * _pitch,
      top: 0,
      width: _pitch,
      height: _tall,
      child: Center(
        child: SizedBox.square(dimension: d, child: dot),
      ),
    );
  }
}

class _Turn extends Intent {
  const _Turn(this.way);

  final int way;
}

class _Dot extends StatefulWidget {
  const _Dot({
    super.key,
    required this.current,
    required this.fade,
    required this.other,
    required this.currentColor,
  });

  final bool current;
  final Duration fade;
  final Color other, currentColor;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _lit = AnimationController(
    vsync: this,
    value: widget.current ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Dot old) {
    super.didUpdateWidget(old);
    if (widget.current) {
      _lit.value = 1;
    } else if (old.current) {
      if (Moves.of(context) == Moves.none) {
        _lit.value = 0;
      } else {
        _lit.animateTo(0, duration: widget.fade, curve: Curves.easeOut);
      }
    }
  }

  @override
  void dispose() {
    _lit.dispose();
    super.dispose();
  }

  @override
  // The current colour over the other, so a dot that fades goes straight from the one to the other (white over black at .25 on the
  // platter would pass through a darker grey than either if the two were mixed).
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: const CircleBorder(),
      color: widget.other,
    ),
    child: AnimatedBuilder(
      animation: _lit,
      builder: (context, _) => DecoratedBox(
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          color: widget.currentColor.withValues(
            alpha: widget.currentColor.a * _lit.value,
          ),
        ),
      ),
    ),
  );
}

// The page behind, blurred, saturated and lifted or pressed in a capsule; [shown] brings it in by blurring and toning together.
class _Platter extends StatelessWidget {
  const _Platter({required this.shown, required this.dark});

  final double shown, dark;

  @override
  Widget build(BuildContext context) {
    final base = _lift.light.base + (_lift.dark.base - _lift.light.base) * dark,
        keep = _lift.light.keep + (_lift.dark.keep - _lift.light.keep) * dark,
        blur = Soft.points(_blur * shown);
    const w = [.2126, .7152, .0722];
    final m = <double>[];
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final full =
            keep * ((1 - _saturation) * w[c] + (r == c ? _saturation : 0));
        m.add((r == c ? 1 : 0) + (full - (r == c ? 1 : 0)) * shown);
      }
      m
        ..add(0)
        ..add(base * shown);
    }
    m.addAll([0, 0, 0, 1, 0]);
    return GlassClipRSuperellipse(
      borderRadius: const BorderRadius.all(Radius.circular(13)),
      child: BackdropFilter(
        filter: ImageFilter.compose(
          outer: ColorFilter.matrix(m),
          inner: ImageFilter.blur(
            sigmaX: blur,
            sigmaY: blur,
            tileMode: TileMode.mirror,
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

// Apple's pull to refresh: the list follows the finger, and as the
// gap above it opens a spinner of eight spokes, 30 points across, 40 under the gap's top edge, comes in a spoke at a time clockwise from
// twelve o'clock, each darkening on its own ease from where it starts to full, 58 % black, all full together. Then the refresh starts, with
// the finger still down, and the list holds 60 points down until it is done.
//
// These go by the finger's way past the top, as iOS's list would have come for it: iOS's gives way less than Flutter's, so the finger's way
// is turned into iOS's. All of it goes by the list's height: on lists of 956, 874, 1210 and 834 points the refresh starts a fifth of the
// height down (191, 175, 242 and 167 points; 335, 310, 455 and 290 of finger). The spokes start at the shares below and are full as the refresh
// starts (each within 11 of 255 of an ease in and out).
// The spinner's middle is 146 down an iPhone 17 Pro (iOS 27.2), 30 under where a page begins below a small title: the gap opens at the foot of
// the bar's buttons, [_barFoot] over that.
const _barFoot = 10.0,
    _gapToSpinner = 40.0,
    _spinAcross = 30.0,
    _spokeIn = 5.3,
    _spokeWide = 10 / 3,
    _refreshAt = .2,
    _refreshHold = 60.0,
    _fullSpoke = .576;
// A Mac's, pulled by two fingers (SwiftUI's ScrollView, macOS 27.3): the spinner is 24 across, 32.5 under where the page begins, and its spokes darken
// all together with the list's way down, to 55 % at 105 points, where the refresh starts. The list holds 65 down, and the shading comes over the spokes as
// they turn: unlike an iPhone's the seven ahead of the darkest are lighter by turns, down to 25 %. Done, the list goes up in .28 s, slowly at both
// ends, and the spinner becomes smaller and lighter by as much as it has gone.
const _gapToSpinnerMac = 32.5,
    _spinAcrossMac = 24.0,
    _refreshAtMac = 105.0,
    _refreshHoldMac = 65.0,
    _fullSpokeMac = .55,
    _trailMac = [.55, .51, .46, .42, .38, .33, .29, .25];
const _upMac = Duration(milliseconds: 280);
const _turnHalfMac = SpringDescription(mass: 1, stiffness: 11, damping: 7.6);
const _spokeFrom = [.018, .061, .097, .116, .128, .135, .141, .146];

// Let go, the list comes back to its hold quickest at first, settled in .5 s: a spring of no overshoot at ω0 17.
final _toHold = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 300,
  ratio: 1,
);

// Once it starts, the spokes turn half a round on a slow spring (ω0 3.5: 21 degrees after .15 s, 89 after .47, 167 after 1.24), as the
// shading of a spinner comes over them in .65 s: the darkest spoke goes round clockwise, one every .11 s, the seven behind it lighter by
// turns, from 37 % to 6 %.
final _turnHalf = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 12.25,
  ratio: 1,
);
const _shadeIn = Duration(milliseconds: 650), _spokeStep = 110;
const _trail = [.365, .318, .282, .231, .188, .149, .118, .059];

/// Pull to refresh for a scroll view that bounces, as iOS lists have it: pulled down far enough, [child] holds its place a little way down
/// with a spinner over it until [onRefresh] completes.
///
/// [child] is a vertical scroll view that bounces, as [GlassBouncingScrollPhysics] does. The spinner shows in the gap that opens above the list: in a [GlassBarRoom]
/// right under the bar's buttons, over a large title, which moves down with the list. Under a [GlassNavigationBar] that you lay over the list
/// yourself, say where with [edgeOffset] and give the bar the list's controller.
///
/// ```dart
/// GlassBarRoom(
///   bar: GlassNavigationBar(title: const Text('Mail'), large: true),
///   builder: (context, top) => GlassRefreshControl(
///     onRefresh: () => mail.fetch(),
///     child: ListView(padding: EdgeInsets.only(top: top), physics: const GlassBouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()), children: rows),
///   ),
/// )
/// ```
///
/// With a Mac's sizes two fingers on a trackpad pull it, as on a Mac. A mouse can't, nor can a trackpad in a browser, so give the page a button or a menu
/// row with Command-R too: both call [GlassRefreshControlState.refresh], which starts one from anywhere.
///
/// A screen reader gets a "Refresh" action on the list and hears when a refresh starts and ends.
class GlassRefreshControl extends StatefulWidget {
  /// Pull to refresh for [child].
  const GlassRefreshControl({
    super.key,
    required this.onRefresh,
    required this.child,
    this.edgeOffset,
    this.brightness,
    this.semanticLabel,
  });

  /// Refreshes; the list stays down until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view, vertical and bouncing.
  final Widget child;

  /// How far under the top of [child] the gap above the list opens. When null, where the bar's buttons end that a [GlassBarRoom] lays over
  /// the page ([RawScrollPadding.scrolled]), and without one at the safe area's top. For a reversed list, measured from the bottom.
  final double? edgeOffset;

  /// Light or dark, for the spinner; the platform's when null.
  final Brightness? brightness;

  /// The screen reader's action; the words of [RawWidgetsLocalizations] when null.
  final String? semanticLabel;

  @override
  State<GlassRefreshControl> createState() => GlassRefreshControlState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('edgeOffset', edgeOffset, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The state of a [GlassRefreshControl]: [refresh] starts a refresh.
///
/// ```dart
/// final refresher = GlobalKey<GlassRefreshControlState>();
///
/// // In build:
/// GlassRefreshControl(key: refresher, onRefresh: mail.fetch, child: list);
///
/// // From a menu or a key, the list comes down and the spinner shows as if pulled:
/// await refresher.currentState?.refresh();
/// ```
class GlassRefreshControlState extends State<GlassRefreshControl>
    with TickerProviderStateMixin {
  final _pull = ValueNotifier(0.0), _opened = ValueNotifier(0.0);
  // The finger's way past the top while it is down, from where it touched (as iOS counts it, the way before the list moves included); once it
  // lets go, its share of the list's way down is kept as the list goes back.
  double _travel = 0, _letGoTravel = 0, _letGoPull = 0, _anchor = 0;
  bool _letGo = false;

  // How far iOS's list would have come down for [travel], as a share of its height. It moves once the finger is 10 points on its way.
  double _share(double travel) {
    final list = _position;
    if (list == null || !list.hasViewportDimension) return 0;
    final height = list.viewportDimension;
    return height > 0 ? iosPull(math.max(0, travel - 10), height) / height : 0;
  }

  int? _pointer;
  late final _turn = AnimationController.unbounded(vsync: this);
  late final _shade = AnimationController(vsync: this, duration: _shadeIn);
  // The spinner while it refreshes; out of sight it stands still.
  late final _spin = RawLoop(
    vsync: this,
    time: const Duration(milliseconds: 8 * _spokeStep),
    steps: 8,
  );
  // Where the list is; an app may show something else in its place while it refreshes, or another list.
  BuildContext? _list;
  _Holding? _held;
  bool _refreshing = false, _leaving = false, _drag = false;
  // A refresh can finish while the same fingers are still pulling.
  bool _triggered = false;

  /// Whether a refresh is under way.
  bool get refreshing => _refreshing;

  bool get _hasList => _list?.mounted ?? false;

  ScrollPosition? get _position =>
      _hasList ? Scrollable.maybeOf(_list!)?.position : null;

  // The list two fingers pull further than others with a Mac's sizes, by its [Scrollable].
  BuildContext? _marked;
  void _mark(BuildContext? scrollable) {
    if (identical(scrollable, _marked)) return;
    if (_marked case final old?) markRefreshed(old, false);
    if (scrollable != null) markRefreshed(scrollable, true);
    _marked = scrollable;
  }

  bool _mac = false;
  double get _holdAt => _mac ? _refreshHoldMac : _refreshHold;

  // The hold is always past the start of the list. In a reversed list the gap opens upwards from the bottom.
  bool _up = false;
  double _along(double dy) => _up ? -dy : dy;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mac = macSizesAt(context);
  }

  // Takes the list at [list] as the one to pull. After another one it starts anew, as the finger that pulled the last has no hold of it, and
  // comes down too while that refreshes.
  void _find(BuildContext list, AxisDirection direction) {
    final up = direction == AxisDirection.up;
    if (_up != up) setState(() => _up = up);
    if (identical(list, _list)) return;
    final first = _list == null;
    _list = list;
    _mark(Scrollable.maybeOf(list)?.context);
    if (first) return;
    _drag = false;
    _triggered = false;
    _letGo = true;
    _travel = _letGoTravel = _letGoPull = 0;
    _opened.value = 0;
    final position = _position;
    if (position == null || !position.hasPixels) return;
    _pull.value = math.max(0, position.minScrollExtent - position.pixels);
    if (_refreshing && position.pixels <= position.minScrollExtent) {
      _hold(position);
    }
  }

  @override
  void dispose() {
    _mark(null);
    _spin.dispose();
    _turn.dispose();
    _shade.dispose();
    _pull.dispose();
    _opened.dispose();
    super.dispose();
  }

  /// Starts a refresh, as a pull does; the list comes down to show the spinner. Completes when [GlassRefreshControl.onRefresh] does.
  Future<void> refresh() async {
    if (_refreshing || !mounted) return;
    setState(() {
      _refreshing = true;
      _leaving = false;
    });
    final calm = Moves.of(context) == Moves.none,
        words = RawWidgetsLocalizations.of(context),
        view = View.of(context),
        way = Directionality.of(context);
    RawHaptics.of(context).thresholdCrossed?.call();
    unawaited(
      SemanticsService.sendAnnouncement(view, words.refreshingMessage, way),
    );
    _turn.value = 0;
    if (!calm) {
      final spring = _mac ? _turnHalfMac : _turnHalf;
      unawaited(_turn.animateWith(SpringSimulation(spring, 0, math.pi, 0)));
    }
    _shade.value = 0;
    unawaited(switch ((calm, _mac)) {
      (true, _) => _shade.forward(from: 1),
      (_, true) => _shade.animateWith(SpringSimulation(_turnHalfMac, 0, 1, 0)),
      _ => _shade.forward(),
    });
    _spin.restart();
    if (_position case final position?
        when position.pixels >= position.minScrollExtent - _holdAt && !_drag) {
      _hold(position);
    }
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        // Done, the spinner goes at once (55.45) and the list back up; a Mac's goes with the list.
        final held = _held?.on ?? false, position = _position;
        _travel = _letGoTravel = 0;
        setState(() {
          _refreshing = false;
          _leaving =
              _mac &&
              held &&
              position != null &&
              position.pixels != position.minScrollExtent &&
              Moves.of(context) != Moves.none;
        });
        if (!_leaving) {
          // A refresh can finish before the list has moved at all.
          if (_mac && held) _turn.stop();
          _noSpinner();
        }
        unawaited(
          SemanticsService.sendAnnouncement(view, words.refreshedMessage, way),
        );
        if (position is ScrollActivityDelegate && held) {
          _leaving
              ? _leave(position!)
              : (position as ScrollActivityDelegate).goBallistic(0);
        }
      }
    }
  }

  // A Mac's list goes up and takes the spinner along.
  void _leave(ScrollPosition position) {
    late final _Holding up;
    up = _Holding(
      position as ScrollActivityDelegate,
      vsync: this,
      from: position.pixels,
      to: position.minScrollExtent,
      by: (move, to) =>
          move.animateTo(to, duration: _upMac, curve: Curves.easeInOut),
      // Also where a finger takes the list on its way.
      arrived: () {
        if (mounted && _leaving) {
          setState(() => _leaving = false);
          _noSpinner();
        }
        // A change of physics takes the motion to a new position.
        if (up.on) up.delegate.goBallistic(0);
      },
    );
    position.beginActivity(up);
  }

  void _noSpinner() {
    _spin.stop();
    _shade.value = 0;
    _opened.value = 0;
  }

  // The list's own position comes down to the hold on a spring and stays there, whatever the list's physics would do.
  void _hold(ScrollPosition position) {
    if (position is! ScrollActivityDelegate || (_held?.on ?? false)) return;
    final delegate = position as ScrollActivityDelegate,
        to = position.minScrollExtent - _holdAt;
    final from = Moves.of(context) == Moves.none ? to : position.pixels;
    void still() => position.beginActivity(
      _held = _Holding(delegate, vsync: this, from: to, to: to),
    );
    if (from == to) return still();
    position.beginActivity(
      _held = _Holding(
        delegate,
        vsync: this,
        from: from,
        to: to,
        by: _mac ? (move, to) => move.animateWith(MacReturn(from, to)) : null,
        arrived: () => (_held?.on ?? false) ? still() : null,
      ),
    );
  }

  // Finds the list once it is laid out, so that a refresh started from elsewhere can bring it down.
  bool _measured(ScrollMetricsNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      _find(n.context, n.metrics.axisDirection);
    }
    return false;
  }

  void _touched(PointerDownEvent e) {
    if (_pointer != null || !mounted) return;
    _pointer = e.pointer;
    _anchor = _along(e.position.dy);
    _travel = 0;
  }

  void _moved(PointerMoveEvent e) {
    // A finger goes on telling where it is after the app has taken all this away in the middle of its pull.
    if (!mounted) return;
    final position = _position;
    if (e.pointer != _pointer || position == null || !position.hasPixels) {
      return;
    }
    // Only the finger's way past the start of the list counts.
    final at = _along(e.position.dy);
    _anchor = position.pixels > position.minScrollExtent + .5
        ? at
        : math.min(_anchor, at);
    _travel = math.max(0, at - _anchor);
    if (_letGo || _mac) return;
    _opened.value = _share(_travel);
    _tryRefresh();
  }

  void _tryRefresh() {
    if (_drag && !_triggered && !_refreshing && _opened.value >= _refreshAt) {
      _triggered = true;
      unawaited(refresh());
    }
  }

  void _lifted(PointerEvent e) {
    if (e.pointer == _pointer) _pointer = null;
  }

  bool _scrolled(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n.context case final list?) _find(list, n.metrics.axisDirection);
    final position = n.context == null ? null : _position;
    final pull = math.max(0.0, n.metrics.minScrollExtent - n.metrics.pixels);
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _drag = true;
      _triggered = false;
      _letGo = false;
    } else if (n is ScrollUpdateNotification && n.dragDetails != null) {
      _drag = true;
      _letGo = false;
      // Dragged with no finger down (a trackpad): its way past the start as the list has it.
      if (_pointer == null) {
        _travel = pull > 0
            ? math.max(0, _travel + _along(n.dragDetails!.delta.dy))
            : 0;
      }
    } else if (n is ScrollEndNotification && _drag) {
      _drag = false;
      _letGo = true;
      _letGoTravel = _travel;
      _letGoPull = pull;
    }
    _pull.value = pull;
    _opened.value = _mac
        ? _refreshAt * pull / _refreshAtMac
        : _share(
            !_letGo
                ? _travel
                : (_letGoPull > 0
                      ? _letGoTravel * math.min(pull / _letGoPull, 1)
                      : 0),
          );
    if (n is ScrollUpdateNotification && n.dragDetails != null) {
      _tryRefresh();
    } else if (_refreshing &&
        position != null &&
        !(_held?.on ?? false) &&
        n.metrics.pixels < n.metrics.minScrollExtent) {
      // Let go while it refreshes: the list comes back to the hold, not to its top.
      if (n is ScrollEndNotification ||
          (n is ScrollUpdateNotification && n.dragDetails == null)) {
        _drag = false;
        _hold(position);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bar = RawScrollPadding.maybeOf(context),
        edge =
            widget.edgeOffset ??
            (_up
                ? bar?.scrolled.bottom ?? MediaQuery.paddingOf(context).bottom
                : bar == null
                ? MediaQuery.paddingOf(context).top
                : bar.scrolled.top - (_mac ? 0 : _barFoot)),
        words = RawWidgetsLocalizations.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      customSemanticsActions: {
        CustomSemanticsAction(
          label: widget.semanticLabel ?? words.refreshLabel,
        ): () =>
            unawaited(refresh()),
      },
      child: Listener(
        onPointerDown: _touched,
        onPointerMove: _moved,
        onPointerUp: _lifted,
        onPointerCancel: _lifted,
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: _measured,
          child: NotificationListener<ScrollNotification>(
            onNotification: _scrolled,
            child: Stack(
              children: [
                widget.child,
                Positioned(
                  top: _up ? null : edge,
                  bottom: _up ? edge : null,
                  left: 0,
                  right: 0,
                  height: _gapToSpinner + _spinAcross / 2 + _holdAt,
                  child: IgnorePointer(
                    child: TonesChange(
                      brightness: widget.brightness,
                      builder: (context, dark, strong) => ExcludeSemantics(
                        child: CustomPaint(
                          painter: _RefreshPainter(
                            pull: _pull,
                            opened: _opened,
                            turn: _turn,
                            shade: _shade,
                            step: _spin,
                            refreshing: _refreshing,
                            leaving: _leaving,
                            mac: _mac,
                            up: _up,
                            there: () => _hasList,
                            ink: Color.lerp(
                              const Color(0xFF000000),
                              const Color(0xFFEBEBF5),
                              dark,
                            )!,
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
      ),
    );
  }
}

// Holds a list's position where a refresh shows: one comes there on a spring, or by [by], and calls [arrived], one stays. A finger, or the list's own
// physics once the refresh is done, take over.
class _Holding extends ScrollActivity {
  _Holding(
    super.delegate, {
    required TickerProvider vsync,
    required double from,
    required double to,
    TickerFuture Function(AnimationController move, double to)? by,
    VoidCallback? arrived,
  }) : _moving = from != to {
    _move = AnimationController.unbounded(vsync: vsync, value: from)
      ..addListener(() => delegate.setPixels(_move.value));
    if (_moving) {
      (by?.call(_move, to) ??
              _move.animateWith(SpringSimulation(_toHold, from, to, 0)))
          .whenCompleteOrCancel(() => arrived?.call());
    }
  }

  late final AnimationController _move;
  final bool _moving;

  /// Whether it still holds the list: a finger, or the list's own motion, ends it.
  bool on = true;

  @override
  bool get shouldIgnorePointer => false;

  @override
  bool get isScrolling => _moving;

  @override
  double get velocity => _move.velocity;

  // New rows while it refreshes leave it where it is.
  @override
  void applyNewDimensions() {}

  @override
  void dispose() {
    on = false;
    _move.dispose();
    super.dispose();
  }
}

class _RefreshPainter extends CustomPainter {
  _RefreshPainter({
    required this.pull,
    required this.opened,
    required this.turn,
    required this.shade,
    required this.step,
    required this.refreshing,
    required this.leaving,
    required this.mac,
    required this.up,
    required this.there,
    required this.ink,
  }) : super(repaint: Listenable.merge([pull, opened, turn, shade, step]));

  final ValueListenable<double> pull, opened, turn, shade;
  final RawLoop step;
  final bool refreshing, leaving, mac, up;

  /// Whether there is a list: with none there is no gap over it.
  final bool Function() there;
  final Color ink;

  // How dark a spoke is once the list is [opened] by so much of its height.
  double _revealed(int spoke, double opened) {
    if (mac) return _fullSpokeMac * math.min(opened / _refreshAt, 1);
    final from = _spokeFrom[spoke],
        t = ((opened - from) / (_refreshAt - from)).clamp(0.0, 1.0);
    return _fullSpoke * t * t * (3 - 2 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gap = pull.value;
    if (gap <= 0 || !there()) return;
    // In the gap only.
    canvas.clipRect(
      Rect.fromLTWH(0, up ? size.height - gap : 0, size.width, gap),
    );
    // It stays put as the gap opens and goes with the list as it closes past the hold.
    final fromEdge =
        (mac ? _gapToSpinnerMac : _gapToSpinner) +
        (refreshing
            ? math.min(0.0, gap - (mac ? _refreshHoldMac : _refreshHold))
            : 0);
    final centre = Offset(
      size.width / 2,
      up ? size.height - fromEdge : fromEdge,
    );
    final left = leaving ? math.min(gap / _refreshHoldMac, 1.0) : 1.0,
        scale = left * (mac ? _spinAcrossMac / _spinAcross : 1.0),
        full = mac ? _fullSpokeMac : _fullSpoke;
    final paint = Paint()
      ..strokeWidth = _spokeWide * scale
      ..strokeCap = StrokeCap.round;
    final head = step.step,
        mix = mac ? shade.value : Curves.easeInOut.transform(shade.value);
    for (var i = 0; i < 8; i++) {
      final trail = mac ? _trailMac[(i - head) % 8] : _trail[(head - i) % 8],
          shown = refreshing || shade.value > 0
              ? (full + (trail - full) * mix) * left
              : _revealed(i, opened.value);
      if (shown <= 0) continue;
      final angle = turn.value + i * math.pi / 4,
          way = Offset(math.sin(angle), -math.cos(angle));
      paint.color = ink.withValues(alpha: shown);
      canvas.drawLine(
        centre + way * (_spokeIn + _spokeWide / 2) * scale,
        centre + way * (_spinAcross / 2 - _spokeWide / 2) * scale,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RefreshPainter old) =>
      old.refreshing != refreshing ||
      old.leaving != leaving ||
      old.mac != mac ||
      old.up != up ||
      old.ink != ink;
}

// ---------------------------------------------------------------------------------------------------------------- the iPad's columns

// Apple's sidebar (iPad Pro 11-inch, iPadOS 27.2): a column of glass along the start of the screen, from its top to its foot with no
// corners, over the page, which goes on under it (a photograph shows through it). 320 points wide beside one other column, 280 beside two or
// over the page. A head 64 high: the title in its middle, the column's buttons at its end (the toggle a circle of 44, 10 from the top and
// the end). Then the places 52 apart, the chosen one on a capsule of the accent 16 in from both sides (16 to 304, 64 to 116), its icon's
// middle 44 from the start and its words from 66.5; a section's heading takes 54, its words 13 above its foot. A finger held on a place
// marks nothing; it is chosen as the finger lets go.
const _sideWide = 320.0,
    _sideNarrow = 280.0,
    _sideHead = 64.0,
    _sideIn = 16.0,
    _sideButton = 10.0;

/// How a sidebar's places and headings are laid out.
class _SideRows {
  const _SideRows({
    required this.tall,
    required this.inset,
    required this.start,
    required this.gap,
    required this.end,
    required this.above,
    this.words = 17,
    this.line = 1.2,
    this.weight,
    this.chosen,
    this.apple = false,
    this.icon = 24,
    this.corner,
    this.idle = _sideIdle,
    this.heading = 54,
    this.headingWords = 17,
    this.headingWeight = FontWeight.w600,
    this.headingLine = 22,
    this.headingStart = 32,
    this.headingFoot = 12,
    this.headingUnder = .5,
    this.lead = 10,
    this.chevron = 17,
    this.chevronEnd = 29,
    this.badge = 17,
    this.badgeWeight = FontWeight.w400,
    double? insetEnd,
  }) : insetEnd = insetEnd ?? inset;

  /// The least height of a place, and how far its chosen fill keeps from the sidebar's start and from its end.
  final double tall, inset, insetEnd;

  /// The room in a place before its icon, between that and the words, after the words, and above and below them.
  final double start, gap, end, above;

  /// The size of the words and the height of their line in it, their weight, and that of the chosen place's.
  final double words, line;
  final FontWeight? weight, chosen;

  /// Whether the weights are those of Apple's font, and another font takes the next lighter one.
  final bool apple;

  // Another font's strokes are a step heavier: white on dark at 13 points, the stems of Apple's medium are 1.4 points wide, those of Roboto's
  // regular 1.4 and of its medium 2.
  FontWeight? weigh(BuildContext context, FontWeight? weight) =>
      weight == null || !apple || inSystemFont(context)
      ? weight
      : FontWeight.values[weight.value ~/ 100 - 2];

  /// The icon's size, and so the width of the room it stands in.
  final double icon;

  /// The corner of the chosen fill; a capsule's when null.
  final double? corner;

  /// The chosen place's grey while another column is in use.
  final Tones idle;

  /// A heading's height, the size of its words, the line they may grow to before the heading does, the room before and under them, and the
  /// share of what a heading grows by that goes under them.
  final double heading,
      headingWords,
      headingLine,
      headingStart,
      headingFoot,
      headingUnder;

  /// Of a heading that folds its section: the room over it that no press reaches, the size of the words its chevron goes with, and how far the
  /// chevron's square ends before the sidebar's end.
  final double lead, chevron, chevronEnd;

  /// The weight of a heading's words.
  final FontWeight headingWeight;

  /// The size and weight of a count at a place's end.
  final double badge;
  final FontWeight badgeWeight;

  // With larger text a place grows to its words and the room above and below them (on an iPad 61.5 high at the second accessibility size,
  // 33 points for 17; 85.5 at the largest, 53 points, and 147.5 for two lines).
  // A capsule for one line; with more lines its corners stay those of one.
  double round(TextScaler scaler) =>
      corner ?? math.max(tall, scaler.scale(words) * line + 2 * above) / 2;

  // By how much a heading is higher with larger text.
  double headingGrown(TextScaler scaler) =>
      math.max(0, scaler.scale(headingWords) * 1.2 - headingLine);

  // The room over a heading's words, and as much of it as lies over a heading that folds.
  double _over(TextScaler scaler) => math.max(
    0,
    heading - headingLine - headingFoot - headingGrown(scaler) * headingUnder,
  );
  double leadAt(TextScaler scaler) => math.min(lead, _over(scaler));
}

const _splitRows = _SideRows(
  tall: 52,
  inset: _sideIn,
  start: 16,
  gap: 10.5,
  end: 16,
  above: 11,
  chosen: FontWeight.w500,
  headingWeight: FontWeight.w500,
);

// How much larger than usual words of [size] are: for 17, .94 at the second accessibility size and 2.12 at the largest.
double _sideGrown(TextScaler scaler, double size) =>
    scaler.scale(size) / size - 1;

// Straight lines through what Apple's sidebar shows at 17, 33 and 53 points of text, held past the largest: its symbol grows less than the
// words (1.52 times as large at 33, 1.68 at 53), the room it stands in more (24, 43.5, 59.5 wide), the words after it 10.5, 10.5 and 18.5
// further on.
double _sideAt(double grown, double usual, double second, double largest) =>
    grown <= .94
    ? usual + (second - usual) * grown / .94
    : second + (largest - second) * math.min(1.0, (grown - .94) / 1.18);

// A tab view's sidebar is denser (iPad Pro 13-inch, iPadOS 27.2, a TabView with .sidebarAdaptable): 280 wide whatever else shows, the
// places 44 apart from 73 below the top, each capsule 20 in from the start and 16 from the end (an 11-inch), its icon's middle 30 into it and
// its words 55 (icons 38 to 62, words from 75). The buttons of its head are circles of glass 44 across, 8 under the status bar, or 10 from the
// top of a screen without one, and 10 from the end, 12 apart (More… and Hide Sidebar framed 36 across at 174 and 230, their glass 4 larger all
// round), Hide Sidebar last, with the top bar's symbol on it.
const _tabsWide = 280.0,
    _tabsTop = 73.0,
    _tabsKey = 44.0,
    _tabsButton = 8.0,
    _tabsBare = 10.0,
    _tabsEnd = 10.0,
    _tabsGap = 12.0;
// Its headings' words, and a header's, 36 in: 16 into the capsules.
const _tabRows = _SideRows(
  tall: 44,
  inset: 20,
  insetEnd: 16,
  start: 18,
  gap: 13,
  end: 16,
  above: 11,
  chosen: FontWeight.w500,
  headingStart: 36,
  headingWeight: FontWeight.w500,
  chevronEnd: 30.5,
);

// A Mac's sidebar (Mail, macOS 27): places 32 high without a gap, the first 6 under the head's buttons, the chosen one 10 in from both sides
// with a corner of 8.5; words of 13 in medium, the chosen place's in semibold, 37.5 into it; an icon 17 to 18 high, its middle 19 into it; a
// figure at a place's end 11 before it. A heading is as high as a place, its words of 11 in semibold 8 into the places, their middle 22 down.
// Mail's is 200 wide.
const _deskRows = _SideRows(
  tall: 32,
  inset: 10,
  start: 9,
  gap: 8.5,
  end: 11,
  above: 8,
  words: 13,
  line: macLineHeight,
  weight: FontWeight.w500,
  chosen: FontWeight.w600,
  icon: 20,
  corner: 8.5,
  idle: _deskIdle,
  apple: true,
  heading: 32,
  headingWords: 11,
  headingLine: 13.2,
  headingStart: 18,
  headingFoot: 3.4,
  headingUnder: 0,
  lead: 13,
  chevron: 14.2,
  chevronEnd: 10.5,
  badge: 10,
  badgeWeight: FontWeight.w600,
);
const _deskWide = 220.0, _deskGap = 6.0;

// A Mac's sidebar by its edge, measured on macOS 27.3: the pointer takes it from 3 before the edge to 2.5 after it; it is 144 wide at least
// where the app says nothing; dragged past half its least width it folds at once, and comes back in the same drag at half the width it had.
// AppKit has no largest width of its own; ours keeps the page usable.
const _deskLeast = 144.0, _deskMost = 400.0, _pageLeast = 320.0;
const _edgeBefore = 3.0, _edgeWide = 5.5, _edgeStep = 10.0;

// Under 1,024 points wide a tab view's sidebar comes over the page and goes again, as iPadOS's does there (an iPad mini upright, 744 wide,
// and an 11-inch iPad upright, 834): at the start, 280 wide and the screen's height, a shade on the page, 20 percent black in light and 48
// in dark, half there at 70 ms and all but whole at 270 (a spring with no bounce, ω 24). Its glass grows out of the strip's: that slides to
// the start and narrows to the sidebar's width on a spring (ω 36, from 10 ms), and from 115 ms its foot drops to the screen's foot on a
// softer one (ω 18), the sidebar's colour coming over it as it does. What it says goes over in turn: the strip's names fade and blur as it
// slides, Hide Sidebar comes as it reaches the corner, and the places, blurred at first, as its foot comes down. Hide Sidebar, a tap on the
// shade or a place chosen sends it back the other way round: the places go as the foot comes up on a stiffer spring (ω 30), and from 150
// ms the glass glides back into the strip in 120 more, Hide Sidebar giving way to the names as it goes. A second tap on its way turns it
// round from where it is. From 1,024 points it grows out of the strip the same way beside the page, with no shade, the page moving aside
// from the start on a spring (ω 20), and back as it goes.
const _overWide = 1024.0;

// How wide an upright iPad starts with a column beside the page: the sidebar without a list between them, or that list.
const _sideUpright = 744.0, _listUpright = 800.0;
const _overOpen = Duration(milliseconds: 620),
    _overClose = Duration(milliseconds: 280);

// A list beside the sidebar is 340 points wide, plain, with a hairline at its end (280 to 620 on its side; 0 to 340 upright).
const _listWide = 340.0;

// The inspector: a column of glass 280 wide along the end of the screen, from top to foot (930 to 1210 on its side, 554 to 834 upright).
const _inspectorWide = 280.0;

// The columns' glass is greyer than a bar's: over white 230, 234, 238, dark 25, 30, 33 over black. Over a photograph Apple's light column
// passes 0.43 of what lies under it against our bare glass's 0.51, its dark one 0.31 against 0.58: a shade over our glass, 15 and 46
// percent of a cool grey, takes ours there. With more contrast the column is a little lighter (234, 237, 241 over white), with less
// transparency lighter still (239, 244, 247): 11 and 9 percent. Plain columns have a tone of their own instead (ColumnGlass, fitted to Apple's) and only a cool tint, added: 5 levels of green and 9 of blue in light and dark alike. The shade stays for more contrast, whose
// glass keeps a bar's tone, and for less transparency.
const _shade = Tones(
  Color(0x26688889),
  Color(0x75111C22),
  Color(0x1C688889),
  Color(0x75111C22),
);
const _strongShade = Tones(
  Color(0x00688889),
  Color(0x00111C22),
  Color(0x1C688889),
  Color(0x75111C22),
);
const _denseShade = Color(0x17688889);
const _tint = Color(0xFF000509);

class _Shade extends StatelessWidget {
  const _Shade({required this.dark, required this.strong, this.amount = 1});

  final double dark, strong;

  // How much of it there is, as a sidebar growing out of its strip takes it on; never an opacity over it, which would take the tint added to
  // the glass under it away from the glass.
  final double amount;

  @override
  Widget build(BuildContext context) {
    if (GlassScope.reduceTransparencyOf(context)) {
      final color = Color.lerp(_denseShade, _shade.at(dark, strong), dark)!;
      return IgnorePointer(
        child: BesideGlass(
          child: ColoredBox(color: color.withValues(alpha: color.a * amount)),
        ),
      );
    }
    final shade = _strongShade.at(dark, strong);
    return IgnorePointer(
      child: BesideGlass(
        child: CustomPaint(
          painter: _Tint(
            shade.withValues(alpha: shade.a * amount),
            (1 - strong) * amount,
          ),
        ),
      ),
    );
  }
}

// The shade laid over a column's glass, then the tint added to it by [share].
class _Tint extends CustomPainter {
  _Tint(this.shade, this.share);

  final Color shade;
  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    if (shade.a > 0) canvas.drawRect(all, Paint()..color = shade);
    if (share > 0) {
      canvas.drawRect(
        all,
        Paint()
          ..color = Color.from(
            alpha: 1,
            red: 0,
            green: _tint.g * share,
            blue: _tint.b * share,
          )
          ..blendMode = BlendMode.plus,
      );
    }
  }

  @override
  bool shouldRepaint(_Tint old) => old.shade != shade || old.share != share;
}

// The words: black or white, the headings a soft grey; the chosen place's words and icon white on the accent.
const _sideInk = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

/// One place in a [GlassSidebar]: its icon and its name.
///
/// ```dart
/// GlassSidebarItem(value: Box.drafts, icon: const Icon(Symbols.draft), label: const Text('Drafts'))
/// ```
@immutable
class GlassSidebarItem<T> {
  /// Creates a place that stands for [value].
  const GlassSidebarItem({
    required this.value,
    required this.icon,
    required this.label,
    this.badge,
    this.enabled = true,
    this.semanticLabel,
  });

  /// What choosing it chooses.
  final T value;

  /// Its icon, in the accent, white while it is chosen.
  final Widget icon;

  /// Its name, mostly a [Text].
  final Widget label;

  /// A count or a short word at its end in grey, as SwiftUI's `.badge` in a sidebar: a [Text]. Leave it null for a count of 0, as Apple shows
  /// none.
  final Widget? badge;

  /// Whether it can be chosen; faint where not.
  final bool enabled;

  /// What a screen reader calls it; its name when null.
  final String? semanticLabel;
}

/// Places of a [GlassSidebar] that belong together, under a heading.
///
/// ```dart
/// GlassSidebarSection(
///   title: const Text('Mailboxes'),
///   items: [
///     GlassSidebarItem(value: Box.inbox, icon: const Icon(Symbols.inbox), label: const Text('Inbox')),
///     GlassSidebarItem(value: Box.sent, icon: const Icon(Symbols.send), label: const Text('Sent')),
///   ],
/// )
/// ```
///
/// With an [onExpansionChanged] it folds under its heading, as the sections of Mail's and Files' sidebars do.
///
/// ```dart
/// GlassSidebarSection(
///   title: const Text('Tags'),
///   expanded: tagsShow,
///   onExpansionChanged: (show) => setState(() => tagsShow = show),
///   items: [GlassSidebarItem(value: Box.red, icon: const Icon(Symbols.sell), label: const Text('Red'))],
/// )
/// ```
@immutable
class GlassSidebarSection<T> {
  /// Creates a section of [items].
  const GlassSidebarSection({
    this.title,
    required this.items,
    this.expanded = true,
    this.onExpansionChanged,
  }) : assert(
         expanded || onExpansionChanged != null,
         'Nobody could open a section that is not expanded and has no onExpansionChanged.',
       ),
       assert(
         onExpansionChanged == null || title != null,
         'A section folds by its title.',
       );

  /// Its heading; none when null.
  final Widget? title;

  /// Its places, in reading order.
  final List<GlassSidebarItem<T>> items;

  /// Whether its places show, where [onExpansionChanged] lets a person fold them.
  ///
  /// A place that is chosen stays so while its section is shut, and nothing is marked then. The arrow keys and letters pass over it.
  final bool expanded;

  /// Called with the new state when a person folds the section or opens it: by a press anywhere on its heading, by the arrow keys on it or by a
  /// screen reader. Set [expanded] to it. Null: the section doesn't fold.
  ///
  /// The heading has a chevron at its end then; with a Mac's sizes it shows under the pointer and while the keyboard is on the heading. Tab
  /// comes to the headings after the chosen place.
  ///
  /// The app keeps which sections are shut, as SwiftUI's `isExpanded` does, also while the sidebar is hidden. To have them so at the next
  /// start, store a name for each section that is shut.
  final ValueChanged<bool>? onExpansionChanged;
}

/// The column of glass along the start of an iPad's screen that lists an app's places, as iPadOS's sidebar does: the chosen one lies on a
/// capsule of the page's accent.
///
/// It reaches from the top of the screen to its foot, over the page, which goes on under it. Put it in a [GlassSplitView], which gives it its
/// width and the button that hides it; on its own it is as wide as its parent. Tab comes to it once, at the chosen place; Up and Down choose
/// the place above and below, and a letter one that starts with it. On a desktop it has the sizes of a Mac's sidebar; a [GlassDevice] chooses. Needs a [GlassScope] above it.
///
/// ```dart
/// GlassSidebar<Box>(
///   title: const Text('Mail'),
///   value: box,
///   onChanged: (value) => setState(() => box = value),
///   sections: [
///     GlassSidebarSection(items: [GlassSidebarItem(value: Box.inbox, icon: const Icon(Symbols.inbox), label: const Text('Inbox'))]),
///   ],
/// )
/// ```
class GlassSidebar<T> extends StatelessWidget {
  /// Creates a sidebar of [sections], [value] chosen.
  const GlassSidebar({
    super.key,
    this.title,
    required this.sections,
    required this.value,
    this.onChanged,
    this.actions = const [],
    this.brightness,
    this.semanticLabel,
  }) : buttons = const [],
       header = null,
       _tabs = false;

  /// Creates the sidebar of an app's tabs, as a tab view's on an iPad: denser than a split view's, 280 points wide, its places 44 apart.
  ///
  /// A tap or a click chooses a place and leaves the keyboard on it, so the arrows work at once, while the place stays grey. An arrow
  /// chooses the place above or below and, as on an iPad, the page follows and takes the keyboard: the next arrow is the page's, Tab goes
  /// straight on to the page's first control, and Shift-Tab comes back. The chosen place lies on the accent only while the keyboard came to
  /// the sidebar by Tab or Shift-Tab, and on grey otherwise. With a Mac's sizes the keyboard stays in the sidebar, as in any list of a Mac's:
  /// the next arrow chooses the next place, and the chosen one is in the accent for as long as it is there, after a click too. A pointer over
  /// a place marks nothing. In a [GlassSplitView.tabs] its head ends
  /// with Hide Sidebar, after [buttons]; while it is hidden, Show Sidebar is the first button of a [GlassTabBar.strip] (its
  /// [GlassTabBar.onShowSidebar]).
  const GlassSidebar.tabs({
    super.key,
    this.header,
    required this.sections,
    required this.value,
    this.onChanged,
    this.buttons = const [],
    this.brightness,
    this.semanticLabel,
  }) : title = null,
       actions = const [],
       _tabs = true;

  /// Its title, in the middle of its head.
  final Widget? title;

  /// A tab view's sidebar's large title ([GlassSidebar.tabs]), as an iPad's: in bold, 22 points (17 with a Mac's sizes), at the start of the
  /// section headings' line, before the first place, which it moves down by its height. It scrolls with the places and, as the sidebar, is
  /// not on a [GlassTabBar.strip]. Mostly a [Text].
  final Widget? header;

  /// Its places, in sections.
  final List<GlassSidebarSection<T>> sections;

  /// The place chosen; none when null.
  final T? value;

  /// Called with the place a finger, a click or a key chooses, also for every arrow; nothing can be chosen when null.
  final ValueChanged<T>? onChanged;

  /// Buttons at the end of its head, on one capsule of glass; a [GlassSplitView] adds the one that hides the sidebar, except on a desktop,
  /// where its own stands at the head's start.
  final List<GlassBarItem> actions;

  /// The buttons of a tab view's sidebar's head ([GlassSidebar.tabs]), before Hide Sidebar, as an iPad puts More there: each a circle of
  /// glass 44 points across and 12 from the next, a [GlassButton.round] or a [GlassMenu] with an icon on it. Each is given a square of 44
  /// (36 with a Mac's sizes), whatever its own size, and keeps it at every size of text, as a bar's buttons do; its icon grows no more than
  /// a bar's.
  final List<Widget> buttons;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What a screen reader calls the list of places.
  final String? semanticLabel;

  // Whether it lists an app's tabs (GlassSidebar.tabs).
  final bool _tabs;

  @override
  Widget build(BuildContext context) {
    final column = _column(context);
    return column is _StackedSidebar<T>
        ? column
        : ColumnGround(brightness: brightness, child: column);
  }

  Widget _column(BuildContext context) {
    final stacked = _Stacked.maybeOf(context, _Column.side) != null;
    assert(
      (stacked ? false : _SplitScope.tabsOf(context) ?? _tabs) == _tabs,
      _tabs
          ? 'A GlassSidebar.tabs belongs in a GlassSplitView.tabs.'
          : 'The sidebar of a GlassSplitView.tabs is a GlassSidebar.tabs.',
    );
    // At the foot of a narrow split view's stack it is a page of its own, a list as an iPhone's.
    if (stacked) {
      return _StackedSidebar<T>(sidebar: this);
    }
    final safe = MediaQuery.paddingOf(context),
        hide = _SplitScope.hideOf(context),
        title = this.title;
    final desk = macSizesAt(context), key = Sizes.of(context).key;
    _SplitScope.deskOf(context)?.call(desk);
    // Its head is on the line of the page's bar. A tab view's stands 8 under the safe area's top on an iPad, and on that line on a phone.
    final head = desk || !_tabs
        ? glassHeadTop(context)
        : GlassNavigationBar.topOf(context) -
              (MediaQuery.sizeOf(context).shortestSide >= 600
                  ? 0
                  : _tabsButton);
    // Where the places start: on a desktop close under the head's buttons.
    final top =
        head +
        (desk
            ? _sideButton + _tabsKey + _deskGap
            : _tabs
            ? _tabsTop
            : _sideHead);
    // Of a tab view's sidebar only the chosen place is on the keyboard's way, else the first that can be chosen: Tab comes to it and goes on.
    final places = [
          for (final section in sections)
            if (section.expanded) ...section.items,
        ],
        open = [
          for (final item in places)
            if (item.enabled) item,
        ];
    final entry = open.any((item) => item.value == value)
        ? value
        : open.firstOrNull?.value;
    // On a Mac the arrows choose and the keyboard stays, as in any list there; so it does in an iPad's split view.
    final asList = desk || !_tabs;
    final toPage = _SplitScope.toPageOf(context);
    void step(int by) {
      final choose = onChanged,
          at = open.indexWhere((item) => item.value == value);
      if (choose == null || open.isEmpty) return;
      final next = at < 0
          ? (by > 0 ? 0 : open.length - 1)
          : (at + by).clamp(0, open.length - 1);
      if (next != at) choose(open[next].value);
      // Once an arrow has chosen, an iPad's tab view gives the keyboard to the page: the chosen place grey at once, a second arrow choosing
      // nothing more and ↑ not coming back (the same after a tap).
      toPage?.call();
    }

    final hideLabel = _SplitScope.hideLabelOf(context),
        side = _SideMorph.of(context),
        morph = side?.morph,
        words = side?.words,
        from = side?.strip;
    final capsule = [
      ...actions,
      if (hide != null)
        GlassBarItem(
          icon: const SidebarGlyph(),
          semanticLabel: hideLabel,
          onPressed: hide,
        ),
    ];
    // Growing out of a strip over the page, what lies on its glass is cut to it.
    Widget cut(Widget child) => RoundClip(
      clipper: morph == null ? null : _MorphCut(morph.glass, morph.round),
      clipBehavior: morph == null ? Clip.none : Clip.antiAlias,
      child: child,
    );
    return OnGlass(
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) {
          final ink = _sideInk.at(dark, strong),
              shape = desk
                  ? _deskRows
                  : _tabs
                  ? _tabRows
                  : _splitRows;
          final rows = <Widget>[];
          // As an iPad's: its words from 8 above where the first place stood, the places after it.
          if (header case final header?) {
            rows.add(
              Transform.translate(
                offset: const Offset(0, -8),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: shape.headingStart,
                  ),
                  child: Semantics(
                    container: true,
                    header: true,
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: desk ? 17 : 22,
                        fontWeight: shape.weigh(context, FontWeight.w700),
                        height: 1.2,
                        leadingDistribution: TextLeadingDistribution.even,
                        color: ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      child: header,
                    ),
                  ),
                ),
              ),
            );
          }
          Widget place(GlassSidebarItem<T> item) {
            final choose = onChanged == null || !item.enabled
                ? null
                : () => onChanged!(item.value);
            Widget row([VoidCallback? press, FocusNode? node]) =>
                _SidebarRow<T>(
                  item: item,
                  chosen: item.value == value,
                  onChosen: press ?? choose,
                  node: node,
                  ink: ink,
                  dark: dark,
                  strong: strong,
                  shape: shape,
                  tabs: _tabs,
                  traversable: asList || item.value == entry,
                );
            final at = open.indexOf(item);
            // One of a section that shuts is no longer in the list the arrows go through.
            return choose == null || !asList || at < 0
                ? row()
                : RawListSelectionItem<int>(
                    value: at,
                    builder: (context, on) => row(on.press, on.focusNode),
                  );
          }

          // Tab comes to the chosen place first, then to the headings that fold.
          final folds = sections.any(
            (section) => section.onExpansionChanged != null,
          );
          Widget turn(double at, Widget child) => folds
              ? FocusTraversalOrder(order: NumericFocusOrder(at), child: child)
              : child;
          for (final (i, section) in sections.indexed) {
            final heading = section.title,
                fold = section.onExpansionChanged,
                items = [
                  for (final item in section.items) turn(0, place(item)),
                ];
            Widget title({
              Animation<double>? turn,
              bool chevron = true,
              bool focused = false,
            }) => _SideHeading(
              shape: shape,
              dark: dark,
              strong: strong,
              // In a tab view's sidebar and on a Mac the secondary tone, a step from the column's glass under it; in an iPad's split view the plain
              // grey, which takes no colour from the page.
              style: _tabs || desk
                  ? glassTextStyle(GlassTextTone.secondary, dark, strong)
                  : TextStyle(color: _name.at(dark, strong)),
              ink: _tabs || desk ? null : ink,
              turn: turn,
              chevron: chevron,
              focused: focused,
              child: heading!,
            );
            if (heading == null || fold == null) {
              if (heading != null) rows.add(title());
              rows.addAll(items);
              continue;
            }
            rows.add(
              turn(
                i + 1,
                FoldSection(
                  expanded: section.expanded,
                  onExpansionChanged: fold,
                  above: shape.leadAt(MediaQuery.textScalerOf(context)),
                  heading: (
                    context, {
                    required turn,
                    required chevron,
                    required focused,
                  }) => title(turn: turn, chevron: chevron, focused: focused),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: items,
                  ),
                ),
              ),
            );
          }
          // A menu from its head stays over it, as an iPad's from a sidebar's head does.
          return UnfoldColumn(
            child: Stack(
              // Growing out of a strip, its glass lies where the strip's did, out of its own place.
              clipBehavior: morph == null || morph.whole
                  ? Clip.hardEdge
                  : Clip.none,
              children: [
                // No corners and no rim where it meets the screen's edges: the glass goes on past them.
                if (morph == null)
                  PositionedDirectional(
                    start: -40,
                    top: -40,
                    bottom: -40,
                    end: 0,
                    child: ColumnGlass(
                      child: GlassPanel(
                        thin: 1,
                        child: Glass(
                          shape: const GlassShape.rounded(0),
                          brightness: brightness,
                        ),
                      ),
                    ),
                  )
                else
                  // It is the strip's glass where it leaves the strip and comes back to it, and takes on the column's on the way.
                  Positioned.fromRect(
                    rect: morph.glass,
                    child: GlassFromBar(
                      share: morph.tone,
                      kind: from?.kind ?? GlassKind.regular,
                      tint: from?.tint,
                      child: ColumnGlass(
                        child: GlassPanel(
                          thin: 1,
                          child: Glass(
                            shape: GlassShape.rounded(morph.round),
                            brightness: brightness,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (morph == null)
                  Positioned.fill(
                    child: _Shade(dark: dark, strong: strong),
                  )
                else
                  // The sidebar's own colour comes over the strip's glass as it grows, on the glass alone.
                  Positioned.fromRect(
                    rect: morph.glass,
                    child: RoundClip(
                      borderRadius: BorderRadius.circular(morph.round),
                      child: _Shade(
                        dark: dark,
                        strong: strong,
                        amount: morph.tone,
                      ),
                    ),
                  ),
                // The strip's names on its glass as they fade and blur, or come back.
                if (morph != null && words != null && morph.named > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: cut(
                        CustomSingleChildLayout(
                          delegate: _NamesPlace(morph, words.at),
                          child: Opacity(
                            opacity: morph.named,
                            child: ImageFiltered(
                              enabled: morph.namesBlur > .05,
                              imageFilter: Soft.filter(morph.namesBlur),
                              child: RawImage(
                                image: words.image,
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                cut(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_tabs)
                        _Part(
                          head: true,
                          child: _SideHead(
                            child: SizedBox(
                              height: top,
                              child: hide == null && buttons.isEmpty
                                  ? null
                                  : Align(
                                      alignment: AlignmentDirectional.topEnd,
                                      child: Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          top:
                                              head +
                                              (desk
                                                  ? _sideButton +
                                                        (_tabsKey - key) / 2
                                                  : head > 0
                                                  ? _tabsButton
                                                  : _tabsBare),
                                          end: (side?.over ?? false) && !desk
                                              ? _tabRows.insetEnd
                                              : _tabsEnd,
                                        ),
                                        // Read in the sidebar's direction, whatever the app's around it: the buttons first, Hide Sidebar last.
                                        child: Semantics(
                                          container: true,
                                          textDirection: Directionality.of(
                                            context,
                                          ),
                                          // Off glass they have no background, as a bar's buttons there.
                                          child: BarButtons(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              spacing: key == _tabsKey
                                                  ? _tabsGap
                                                  : 8,
                                              children: [
                                                // Each its glass in its place at every size of text, as a bar's buttons are; only its icon grows, no more
                                                // than a bar's words.
                                                for (final button in [
                                                  ...buttons,
                                                  if (hide != null)
                                                    GlassButton.round(
                                                      diameter: key,
                                                      brightness: brightness,
                                                      semanticLabel: hideLabel,
                                                      onPressed: hide,
                                                      icon:
                                                          const _TopBarGlyph(),
                                                    ),
                                                ])
                                                  SizedBox.square(
                                                    dimension: key,
                                                    child: glassBarText(
                                                      context,
                                                      IconTheme.merge(
                                                        data: IconThemeData(
                                                          size: desk
                                                              ? 18
                                                              : null,
                                                          applyTextScaling:
                                                              true,
                                                        ),
                                                        child: button,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        )
                      else
                        _SideHead(
                          child: SizedBox(
                            height: top,
                            child: Padding(
                              padding: EdgeInsets.only(top: head),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  if (title != null)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      top: 0,
                                      height: _sideHead,
                                      child: Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                                capsule.isEmpty &&
                                                    !_SplitScope.toggledOf(
                                                      context,
                                                    )
                                                ? _sideIn
                                                : 64,
                                          ),
                                          // The title grows no more than a bar's (21 points for 17).
                                          child: Semantics(
                                            container: true,
                                            header: true,
                                            child: BesideGlass(
                                              child: glassBarText(
                                                context,
                                                DefaultTextStyle.merge(
                                                  style: TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.2,
                                                    leadingDistribution:
                                                        TextLeadingDistribution
                                                            .even,
                                                    color: ink,
                                                    decoration:
                                                        TextDecoration.none,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  child: title,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (capsule.isNotEmpty)
                                    PositionedDirectional(
                                      top: _sideButton,
                                      end: _sideButton,
                                      child: GlassButtonGroup(
                                        items: capsule,
                                        brightness: brightness,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: _Part(
                          head: false,
                          child: BesideGlass(
                            child: Semantics(
                              label: semanticLabel,
                              container: semanticLabel != null,
                              child: FocusTraversalGroup(
                                child: _Arrows(
                                  step: asList ? null : step,
                                  child: _Chooses(
                                    on: asList && onChanged != null,
                                    chosen: open.indexWhere(
                                      (item) => item.value == value,
                                    ),
                                    values: [
                                      for (var i = 0; i < open.length; i++) i,
                                    ],
                                    name: (i) => _plain(
                                      open[i].semanticLabel,
                                      open[i].label,
                                    ),
                                    choose: (i) => onChanged!(open[i].value),
                                    child: _PlacesFirst(
                                      on: folds,
                                      child: ListView(
                                        padding: EdgeInsets.only(
                                          bottom: safe.bottom + _sideIn,
                                        ),
                                        primary: false,
                                        children: rows,
                                      ),
                                    ),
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
              ],
            ),
          );
        },
      ),
    );
  }
}

// The heading of a section. At the accessibility sizes its words go on to more lines, the chevron on the first.
class _SideHeading extends StatelessWidget {
  const _SideHeading({
    required this.shape,
    required this.dark,
    required this.strong,
    required this.style,
    required this.ink,
    required this.turn,
    required this.chevron,
    required this.focused,
    required this.child,
  });

  final _SideRows shape;
  final double dark, strong;

  // Its words' colour or step, and its chevron's colour where that is another.
  final TextStyle style;
  final Color? ink;

  // Where it folds the section: how far that is open, whether the chevron shows, and whether the keyboard is on it.
  final Animation<double>? turn;
  final bool chevron, focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context),
        size = shape.headingWords,
        wraps = scaler.scale(size) >= size * 28 / 17,
        grown = shape.headingGrown(scaler),
        turn = this.turn,
        lead = turn == null ? 0.0 : shape.leadAt(scaler),
        above = shape._over(scaler) - lead,
        foot = shape.headingFoot + grown * shape.headingUnder;
    final words = DefaultTextStyle.merge(
      style: TextStyle(
        fontSize: size,
        fontWeight: shape.weigh(context, shape.headingWeight),
        height: 1.2,
        leadingDistribution: TextLeadingDistribution.even,
      ).merge(style),
      maxLines: wraps ? null : 1,
      overflow: turn == null || wraps ? null : TextOverflow.ellipsis,
      child: child,
    );
    final least = BoxConstraints(minHeight: shape.heading + grown - lead);
    if (turn == null) {
      return ConstrainedBox(
        constraints: least,
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              shape.headingStart,
              above,
              shape.headingStart,
              foot,
            ),
            child: Semantics(container: true, header: true, child: words),
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: shape.inset,
        end: shape.insetEnd,
      ),
      child: Ring(
        shown: focused,
        lap: Ring.wide,
        shape: GlassShape.rounded(math.min(shape.round(scaler), 10)),
        child: ConstrainedBox(
          constraints: least,
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                shape.headingStart - shape.inset,
                above,
                math.max(0, shape.chevronEnd - shape.insetEnd),
                foot,
              ),
              child: FoldChevron.beside(
                words,
                FoldChevron(
                  side: scaler.scale(shape.chevron),
                  line: scaler.scale(size) * 1.2,
                  turn: turn,
                  shown: chevron,
                  color: ink ?? _name.at(dark, strong),
                  tone: ink == null ? style.foreground : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Up and down go to the row before and after. In a tab view's sidebar on an iPad they choose the place, and the page follows and takes the
// keyboard (Return then changes nothing). Enter and Space choose what the keyboard is on. Where a list chooses by itself ([_Chooses]) it
// takes the arrows first.
class _Arrows extends StatelessWidget {
  const _Arrows({required this.step, required this.child});

  // Chooses the place so many places on, in a tab view's sidebar; null in a split view's.
  final ValueChanged<int>? step;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final step = this.step;
    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.enter): const ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.numpadEnter):
            const ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.space): const ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.arrowDown): step == null
            ? const NextFocusIntent()
            : const _Step(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): step == null
            ? const PreviousFocusIntent()
            : const _Step(-1),
      },
      child: step == null
          ? child
          : Actions(
              actions: {
                _Step: CallbackAction<_Step>(
                  onInvoke: (intent) => step(intent.by),
                ),
              },
              child: child,
            ),
    );
  }
}

// Where sections fold, Tab comes to the place the list has for it first, then to the headings from the top (their [FocusTraversalOrder]s).
class _PlacesFirst extends StatelessWidget {
  const _PlacesFirst({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => on
      ? FocusTraversalGroup(
          policy: _OrderedAs(FocusTraversalGroup.of(context)),
          child: child,
        )
      : child;
}

// The stops that [_rows] leaves, in the order that is asked for.
class _OrderedAs extends OrderedTraversalPolicy {
  _OrderedAs(this._rows)
    : super(requestFocusCallback: _rows.requestFocusCallback);

  final FocusTraversalPolicy _rows;

  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) => super.sortDescendants(
    _rows.sortDescendants(descendants, currentNode),
    currentNode,
  );
}

// The keys and clicks of a list where one thing is chosen: an arrow chooses the next, a letter one that starts with it.
class _Chooses extends StatelessWidget {
  const _Chooses({
    required this.on,
    required this.values,
    required this.chosen,
    required this.name,
    required this.choose,
    required this.child,
  });

  final bool on;
  // The places in the list of what can be chosen, and the chosen one's; -1 for none.
  final List<int> values;
  final int chosen;
  final String Function(int) name;
  final ValueChanged<int> choose;
  final Widget child;

  @override
  Widget build(BuildContext context) => !on
      ? child
      : RawListSelection<int>(
          values: values,
          selected: {if (chosen >= 0) chosen},
          labelOf: name,
          onChanged: (now) => choose(now.single),
          child: child,
        );
}

// The words of a row for a typed letter: what a screen reader calls it, else its text.
String _plain(String? said, Widget words) =>
    said ??
    switch (words) {
      Text(:final data?) => data,
      Text(:final textSpan?) => textSpan.toPlainText(),
      _ => '',
    };

// The arrows of a tab view's sidebar: the place [by] places on.
class _Step extends Intent {
  const _Step(this.by);

  final int by;
}

// [words] of a row called [label]: where it has one a screen reader hears that in their place.
Widget _saidIn(String? label, Widget words) => ExcludeSemantics(
  excluding: label != null,
  child: CutWords(child: words),
);

class _SidebarRow<T> extends StatefulWidget {
  const _SidebarRow({
    super.key,
    required this.item,
    required this.chosen,
    required this.onChosen,
    this.node,
    required this.ink,
    required this.dark,
    required this.strong,
    required this.shape,
    required this.tabs,
    required this.traversable,
  });

  final GlassSidebarItem<T> item;
  final bool chosen;
  final VoidCallback? onChosen;
  // The list's, where that moves the keyboard; its own when null.
  final FocusNode? node;
  final Color ink;
  final double dark, strong;
  final _SideRows shape;
  // A place of a tab view's sidebar, and whether Tab comes to it.
  final bool tabs, traversable;

  @override
  State<_SidebarRow<T>> createState() => _SidebarRowState<T>();
}

class _SidebarRowState<T> extends State<_SidebarRow<T>> {
  bool _focused = false, _held = false;
  FocusNode? _own;
  FocusNode get _node =>
      widget.node ??
      (_own ??= FocusNode(
        debugLabel: 'GlassSidebar place',
        skipTraversal: !widget.traversable,
      ));

  @override
  void didUpdateWidget(_SidebarRow<T> old) {
    super.didUpdateWidget(old);
    _own?.skipTraversal = !widget.traversable;
    // In a tab view's sidebar the keyboard goes with the choice: the place the arrows choose takes it from the one before.
    if (widget.node == null &&
        widget.tabs &&
        widget.chosen &&
        !old.chosen &&
        (Focus.maybeOf(context, createDependency: false)?.hasFocus ?? false)) {
      _node.requestFocus();
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _hold(bool on) {
    if (on != _held) setState(() => _held = on);
  }

  // Chosen by a tap, a key or a screen reader; over the page the sidebar goes back with it.
  void _choose() {
    widget.onChosen?.call();
    _SplitScope.choseOf(context)?.call();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item,
        chosen = widget.chosen,
        on = widget.onChosen != null,
        desk = macSizesAt(context),
        fades = on && !desk && (widget.tabs || wideMenus(context)),
        faint = _held && fades,
        tint = controlTone(context, widget.dark, widget.strong);
    final fillTint = desk && systemBlue(context)
        ? greyed(context, _macPlace.at(widget.dark, widget.strong))
        : accentUnderWhite(context, widget.dark, widget.strong);
    // In another column than the one in use the chosen place is grey; with more contrast the accent is Apple's darker blue.
    final lit = chosen && GlassSplitView.activeOf(context);
    // The chosen place's capsule is the accent, flat, with no rim (0, 129, 246); in the dark a little lighter (20,
    // 165, 255 over black). In the system's blue, without more contrast or less transparency, it is a colour of the column behind it. On a Mac
    // it is the accent alone, whatever lies behind the column.
    final vibrant =
        lit &&
        !desk &&
        !faint &&
        widget.strong == 0 &&
        !GlassScope.reduceTransparencyOf(context) &&
        systemBlue(context) &&
        greyShare(context) == 0;
    // A pointer over a place marks nothing, on a Mac as on an iPad.
    final fill = vibrant
        ? null
        : lit
        ? Color.lerp(
            fillTint,
            Color.lerp(fillTint, const Color(0xFFFFFFFF), .1),
            desk ? 0 : widget.dark * (1 - widget.strong),
          )!
        : chosen
        ? widget.shape.idle.at(widget.dark, widget.strong)
        : const Color(0x00000000);
    final color = lit
        ? const Color(0xFFFFFFFF)
        : widget.ink.withValues(alpha: item.enabled ? 1 : .3);
    final scaler = MediaQuery.textScalerOf(context),
        size = widget.shape.words,
        grown = _sideGrown(scaler, size),
        // As high as the words' line, which is a whole number of points on a Mac ([macLineHeight]).
        line = desk
            ? (scaler.scale(size) * widget.shape.line).roundToDouble()
            : scaler.scale(size) * widget.shape.line,
        wraps = scaler.scale(size) >= size * 28 / 17,
            // The room an icon has and what it is drawn at, against an iPad's of 24.
            icon =
            widget.shape.icon / 24;
    final rows = widget.shape, round = rows.round(scaler);
    // On the accent white at .8, as a label at the end of a row in UIKit's lists on an iPad, light, dark and with more contrast (204, 230, 253
    // on 0, 129, 246); SwiftUI's `.badge` is white at half, which is harder to read. All white with more contrast: ours.
    final badgeTone = lit
        ? TextStyle(
            color: Color.fromRGBO(255, 255, 255, .8 + .2 * widget.strong),
          )
        : widget.tabs || desk
        ? glassTextStyle(
            GlassTextTone.secondary,
            widget.dark,
            widget.strong,
            opacity: item.enabled ? 1 : .3,
          )
        // An iPad's split view has it in half of the places' own ink.
        : TextStyle(
            color: widget.ink.withValues(
              alpha: (.5 + .2 * widget.strong) * (item.enabled ? 1 : .3),
            ),
          );
    final iconColor = lit
        ? const Color(0xFFFFFFFF)
        : tint.withValues(alpha: item.enabled ? 1 : .3);
    return MergeSemantics(
      child: Semantics(
        selected: chosen,
        button: true,
        enabled: item.enabled,
        label: item.semanticLabel,
        onTap: on ? _choose : null,
        child: FocusableActionDetector(
          enabled: on,
          focusNode: _node,
          mouseCursor: on ? SystemMouseCursors.click : MouseCursor.defer,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {ActivateIntent: RawPressAction<ActivateIntent>(_choose)},
          child: RowTap(
            onHeld: fades ? _hold : null,
            onTap: !on
                ? null
                : () {
                    // A tap in a tab view's sidebar leaves the keyboard on the place it chose, so the arrows go on from there, but the
                    // page stays the column in use: the place grey, as an iPad's after a tap. With a Mac's sizes it is in the accent.
                    if (widget.tabs) {
                      _node.requestFocus();
                      _SplitScope.tappedOf(context)?.call();
                    }
                    _choose();
                  },
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: rows.tall),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: rows.inset,
                  end: rows.insetEnd,
                ),
                // The chosen place shows the keyboard by its accent alone, and so does a tab view's sidebar (no ring on a place).
                child: Ring(
                  shown: _focused && !widget.tabs && !lit,
                  // Within the row: round it, it would lie on the rows beside it.
                  lap: Ring.wide,
                  shape: GlassShape.rounded(round),
                  child: _Capsule(
                    vibrant: vibrant ? _vibrant(widget.dark) : null,
                    fill: faint
                        ? fill?.withValues(alpha: fill.a * _Fading.held)
                        : fill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(round),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        rows.start,
                        rows.above,
                        rows.end,
                        rows.above,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        heightFactor: 1,
                        child: _Fading(
                          faint: faint,
                          child: NameFirst(
                            child: Row(
                              crossAxisAlignment: wraps
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                              children: [
                                // The symbol has its middle on the first line's, whichever of the two is taller.
                                SizedBox(
                                  width: _sideAt(grown, 24, 43.5, 59.5) * icon,
                                  height: line,
                                  child: OverflowBox(
                                    minWidth: 0,
                                    minHeight: 0,
                                    maxHeight: double.infinity,
                                    child: IconTheme.merge(
                                      data: IconThemeData(
                                        size:
                                            _sideAt(grown, 24, 36.5, 40.3) *
                                            icon,
                                        color: iconColor,
                                      ),
                                      child: NameFirst.badgeOnly(
                                        child: RowPicture(child: item.icon),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: _sideAt(
                                    grown,
                                    rows.gap,
                                    rows.gap,
                                    rows.gap + 8,
                                  ),
                                ),
                                Expanded(
                                  child: DefaultTextStyle.merge(
                                    // A tab view's chosen place is named heavier than the others, as an iPad names it in semibold ("Tasks" covers 34.5
                                    // % of its box chosen and 30 % not). Roboto's semibold covers 40 % and its medium comes nearest Apple's.
                                    style: TextStyle(
                                      fontSize: size,
                                      fontWeight: rows.weigh(
                                        context,
                                        chosen ? rows.chosen : rows.weight,
                                      ),
                                      height: rows.line,
                                      leadingDistribution:
                                          TextLeadingDistribution.even,
                                      color: color,
                                      decoration: TextDecoration.none,
                                    ),
                                    // At the accessibility sizes the words go on to more lines (Flagged and Archive on two); smaller, one line.
                                    maxLines: wraps ? null : 1,
                                    overflow: wraps
                                        ? TextOverflow.clip
                                        : TextOverflow.ellipsis,
                                    child: _saidIn(
                                      item.semanticLabel,
                                      item.label,
                                    ),
                                  ),
                                ),
                                // By the first line, as the symbol is.
                                if (item.badge case final badge?)
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 8,
                                    ),
                                    child: SizedBox(
                                      height: line,
                                      child: Center(
                                        widthFactor: 1,
                                        child: DefaultTextStyle.merge(
                                          style: TextStyle(
                                            fontSize: rows.badge,
                                            // Ten points as a tab's name: at 1.2 a browser's font is drawn a point higher.
                                            fontWeight: rows.weigh(
                                              context,
                                              rows.badgeWeight,
                                            ),
                                            height: rows.badge == 10
                                                ? 1.22
                                                : 1.2,
                                            leadingDistribution:
                                                TextLeadingDistribution.even,
                                            decoration: TextDecoration.none,
                                          ).merge(badgeTone),
                                          maxLines: 1,
                                          child: _saidIn(
                                            item.semanticLabel,
                                            badge,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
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

// What is on a place of an iPad's sidebar: faint while a finger or a button is down on it, at once.
class _Fading extends StatelessWidget {
  const _Fading({required this.faint, required this.child});

  // How much of a held place shows.
  static const held = .3;

  final bool faint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Eased(
    to: faint ? held : 1,
    seconds: faint || Moves.of(context) == Moves.none ? 0 : .25,
    curve: Curves.easeOut,
    builder: (context, share, child) => Strength(strength: share, child: child),
    child: child,
  );
}

// The top bar's symbol, on Hide Sidebar in a tab view's sidebar (a window 25 by 19.5 points across its ink, a line 10.5 long 3.4 under
// its top edge, in its middle), drawn as the sidebar's symbol is.
class _TopBarGlyph extends StatelessWidget {
  const _TopBarGlyph();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size = theme.size ?? 24,
        across = theme.applyTextScaling ?? false
            ? MediaQuery.textScalerOf(context).scale(size)
            : size,
        scale = across / size * Sizes.of(context).sign;
    return CustomPaint(
      size: Size.square(across),
      painter: _TopBarPainter(theme.color ?? const Color(0xFF000000), scale),
    );
  }
}

class _TopBarPainter extends CustomPainter {
  const _TopBarPainter(this.color, this.scale);

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), w = 11.5 * scale, h = 9 * scale;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * scale
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 2 * w, height: 2 * h),
        Radius.circular(3.6 * scale),
      ),
      stroke,
    );
    final y = c.dy - h + 3.4 * scale;
    canvas.drawLine(
      Offset(c.dx - 4.5 * scale, y),
      Offset(c.dx + 4.5 * scale, y),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_TopBarPainter old) =>
      old.color != color || old.scale != scale;
}

// The list in a middle column: rows 62.5 points high with a subtitle, the chosen one on a card of its own (ColumnRows); hairlines between the
// rows from where the words start to as far from the other side, none beside the chosen one.
const _listPad = 9.25;

// A choice in a column that is not the one in use is grey: the sidebar's 20 levels darker than its glass in the light, with more contrast too,
// and 21 lighter in the dark.
const _sideIdle = Tones(
  Color(0x16000000),
  Color(0x17FFFFFF),
  Color(0x16000000),
  Color(0x17FFFFFF),
);

// In the dark a Mac's is 29 levels lighter than its sidebar (Mail).
const _deskIdle = Tones(
  Color(0x16000000),
  Color(0x21FFFFFF),
  Color(0x16000000),
  Color(0x21FFFFFF),
);

/// A column list's choice while another column is in use: 233, 233, 235 on white, 223, 223, 225 with more contrast, 38, 38, 41 on black.
const columnIdle = Tones(
  Color(0x16000000),
  Color(0x26FFFFFF),
  Color(0x20000000),
  Color(0x33FFFFFF),
);

/// A column list's hairlines: 232 on white, 42, 42, 44 on black, with more contrast too.
const columnRule = Tones(
  Color(0x17000000),
  Color(0x2AFFFFFF),
  Color(0x17000000),
  Color(0x2AFFFFFF),
);

// The chosen place in the system's blue is no flat paint: Apple's is a colour of the column behind it, the same matrix of its red, green and
// blue over every page (the sidebar over six greys and three colours, light and dark; to the level in all 18). In the dark its red and green
// rise with the column's green and blue and its blue stays full; in the light it has no red, and its green and blue rise with the column's
// red and green. One backdrop filter for the one chosen place.
const _vibrantLight = <double>[
  0,
  0,
  0,
  0,
  0,
  0.19,
  0.092,
  -0.004,
  0,
  65.5,
  0.246,
  0.116,
  -0.006,
  0,
  164.2,
  0,
  0,
  0,
  1,
  0,
];
const _vibrantDark = <double>[
  0,
  0.214,
  0.381,
  0,
  -1,
  0,
  0.214,
  0.381,
  0,
  144.1,
  0,
  0,
  0,
  0,
  255,
  0,
  0,
  0,
  1,
  0,
];

// The chosen place on a Mac where the app keeps the system's blue: the Mac's own blue, a little deeper in the light. With more contrast ours.
const _macPlace = Tones(
  Color(0xFF0070F5),
  Color(0xFF007AFF),
  Color(0xFF1E6EF4),
  Color(0xFF1E6EF4),
);

final _identity = Matrix4.identity().storage;

List<double> _vibrant(double dark) => [
  for (var i = 0; i < 20; i++)
    _vibrantLight[i] + (_vibrantDark[i] - _vibrantLight[i]) * dark,
];

// A chosen place's capsule: [fill], or with [vibrant] the colour matrix of what lies behind it.
class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.vibrant,
    required this.fill,
    this.shape = const StadiumBorder(),
    required this.child,
  });

  final List<double>? vibrant;
  final Color? fill;
  final ShapeBorder shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final matrix = vibrant;
    final box = DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: child,
    );
    if (matrix == null) return box;
    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      // A colour filter composed with nothing: Flutter's web renderer on WebAssembly (3.50) wraps a bare ColorFilter afresh for every frame and
      // can free the filter the next frame still uses, and then the capsule comes out empty; a composed filter keeps its own.
      child: BackdropFilter(
        filter: ImageFilter.compose(
          outer: ColorFilter.matrix(matrix),
          inner: ImageFilter.matrix(
            _identity,
            filterQuality: FilterQuality.none,
          ),
        ),
        child: box,
      ),
    );
  }
}

/// A thing in a [GlassColumnList]: a [title] and, under it, a [subtitle].
///
/// ```dart
/// GlassColumnItem(value: mail.id, title: Text(mail.from), subtitle: Text(mail.subject))
/// ```
@immutable
class GlassColumnItem<T> {
  /// Creates an item for [value].
  const GlassColumnItem({
    required this.value,
    required this.title,
    this.subtitle,
    this.enabled = true,
    this.semanticLabel,
  });

  /// What choosing it chooses.
  final T value;

  /// What it is, in 17-point semibold.
  final Widget title;

  /// More about it, under the title in 15 points at half the ink; white at .7 on the accent.
  final Widget? subtitle;

  /// Whether it can be chosen: at a third of its ink when not.
  final bool enabled;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;
}

/// The list in the middle column of a [GlassSplitView], as iPadOS draws a list with a choice beside a sidebar: rows on the column's plain
/// ground with hairlines between them, and the chosen one on a rounded card, in the accent while its column is the one in use
/// ([GlassSplitView.activeOf]) and grey while another is.
///
/// With a subtitle its rows are 62.5 points high. Tab comes to it once, at the chosen row; Up and Down choose the row before and after, Option
/// with them the first and the last, and a letter one that starts with it, so [onChanged] is called for every arrow. In a narrow split view's
/// stack, where choosing opens a page, the arrows only move the keyboard and Return chooses.
///
/// ```dart
/// GlassColumnList<int>(
///   items: [for (final (i, mail) in mails.indexed) GlassColumnItem(value: i, title: Text(mail.from), subtitle: Text(mail.subject))],
///   value: open,
///   onChanged: (i) => setState(() => open = i),
/// )
/// ```
class GlassColumnList<T> extends StatelessWidget {
  /// Creates a list of [items], [value] chosen.
  const GlassColumnList({
    super.key,
    required this.items,
    required this.value,
    this.onChanged,
    this.controller,
    this.padding,
    this.brightness,
    this.semanticLabel,
  });

  /// Its rows.
  final List<GlassColumnItem<T>> items;

  /// The item chosen; none when null.
  final T? value;

  /// Called with the item a finger or a key chooses; nothing can be chosen when null.
  final ValueChanged<T>? onChanged;

  /// Its scroll position, as a [ListView]'s.
  final ScrollController? controller;

  /// The room around the rows; as a [ListView]'s, the [MediaQuery]'s padding when null.
  final EdgeInsetsGeometry? padding;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final stacked = _Stacked.maybeOf(context, _Column.list),
        covered = stacked == null
            ? null
            : ModalRoute.of(context)?.secondaryAnimation;
    // In a narrow split view's stack its choice shows only while the page it brought up lies over it: grey, fading as that page goes back.
    if (covered != null) {
      return AnimatedBuilder(
        animation: covered,
        builder: (context, _) => _rows(
          context,
          false,
          clampDouble(covered.value, 0, 1),
          stacked!.next,
        ),
      );
    }
    return _rows(context, GlassSplitView.activeOf(context), 1, null);
  }

  // The rows, the chosen one's card at [shown] of its strength; [next] brings up the page once a row is chosen.
  Widget _rows(
    BuildContext context,
    bool active,
    double shown,
    VoidCallback? next,
  ) {
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final idle = (macSizesAt(context) ? calmChosen : columnIdle).at(
              dark,
              strong,
            ),
            ink = _sideInk.at(dark, strong),
            rule = columnRule.at(dark, strong);
        final fill = active
            ? accentRow(context, dark, strong)
            : idle.withValues(alpha: idle.a * shown);
        bool chosen(int i) =>
            shown > 0 && i < items.length && items[i].value == value;
        // Beside its page an arrow chooses. In a narrow split view's stack, where choosing opens a page over the list, it only moves the keyboard.
        final asList = next == null && onChanged != null;
        return Semantics(
          label: semanticLabel,
          container: semanticLabel != null,
          child: FocusTraversalGroup(
            child: _Arrows(
              step: null,
              child: _Chooses(
                on: asList,
                values: [
                  for (final (i, item) in items.indexed)
                    if (item.enabled) i,
                ],
                chosen: items.indexWhere((item) => item.value == value),
                name: (i) => _plain(items[i].semanticLabel, items[i].title),
                choose: (i) => onChanged!(items[i].value),
                child: KeyboardList.builder(
                  controller: controller,
                  primary: controller == null ? false : null,
                  padding: padding,
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i], change = onChanged;
                    final choose = change == null || !item.enabled
                        ? null
                        : () {
                            change(item.value);
                            next?.call();
                          };
                    Widget row([VoidCallback? press, FocusNode? node]) =>
                        _ColumnRow<T>(
                          item: item,
                          chosen: chosen(i),
                          lit: chosen(i) && active,
                          ruled:
                              i < items.length - 1 &&
                              !chosen(i) &&
                              !chosen(i + 1),
                          onChosen: press ?? choose,
                          node: node,
                          ink: ink,
                          fill: fill,
                          rule: rule,
                          strong: strong,
                        );
                    return choose == null || !asList
                        ? row()
                        : RawListSelectionItem<int>(
                            value: i,
                            builder: (context, on) =>
                                row(on.press, on.focusNode),
                          );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ColumnRow<T> extends StatefulWidget {
  const _ColumnRow({
    super.key,
    required this.item,
    required this.chosen,
    required this.lit,
    required this.ruled,
    required this.onChosen,
    this.node,
    required this.ink,
    required this.fill,
    required this.rule,
    required this.strong,
  });

  final GlassColumnItem<T> item;
  final bool chosen, lit, ruled;
  final VoidCallback? onChosen;
  final FocusNode? node;
  final Color ink, fill, rule;
  final double strong;

  @override
  State<_ColumnRow<T>> createState() => _ColumnRowState<T>();
}

class _ColumnRowState<T> extends State<_ColumnRow<T>> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final w = widget,
        item = w.item,
        on = w.onChosen != null,
        subtitle = item.subtitle;
    // On the accent the words are white, the subtitle white at .7 (179, 219, 255 on 0, 136, 255), as a chosen conversation's date in
    // Apple's Messages.
    final ink = (w.lit ? const Color(0xFFFFFFFF) : w.ink).withValues(
      alpha: item.enabled ? 1 : .3,
    );
    // As in the sidebar, a pointer marks no row.
    final fill = w.chosen ? w.fill : const Color(0x00000000);
    final rows = ColumnRows.of(context);
    return MergeSemantics(
      child: Semantics(
        selected: w.chosen,
        button: true,
        enabled: item.enabled,
        label: item.semanticLabel,
        onTap: w.onChosen,
        child: FocusableActionDetector(
          enabled: on,
          focusNode: w.node,
          mouseCursor: on ? SystemMouseCursors.click : MouseCursor.defer,
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: RawPressAction<ActivateIntent>(
              () => w.onChosen?.call(),
            ),
          },
          child: RowTap(
            onTap: w.onChosen,
            child: CustomPaint(
              foregroundPainter: w.ruled ? _ListRule(w.rule, rows.start) : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: rows.inset),
                // The chosen row shows the keyboard by its accent alone.
                child: Ring(
                  shown: _focused && !w.lit,
                  shape: GlassShape.rounded(rows.round),
                  lap: Ring.wide,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: fill,
                      shape: GlassRoundedSuperellipseBorder(
                        borderRadius: BorderRadius.circular(rows.round),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: rows.words,
                        vertical: _listPad,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              fontSize: 17,
                              height: 22 / 17,
                              leadingDistribution: TextLeadingDistribution.even,
                              fontWeight: FontWeight.w600,
                              color: ink,
                              decoration: TextDecoration.none,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: _saidIn(item.semanticLabel, item.title),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            DefaultTextStyle.merge(
                              style: TextStyle(
                                fontSize: 15,
                                height: 20 / 15,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                                // With more contrast deeper, to read well.
                                color: ink.withValues(
                                  alpha:
                                      ink.a *
                                      (w.lit
                                          ? .7 + .3 * w.strong
                                          : .5 + .2 * w.strong),
                                ),
                                decoration: TextDecoration.none,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              child: _saidIn(item.semanticLabel, subtitle),
                            ),
                          ],
                        ],
                      ),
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

// A hairline along the foot of a list's row, the words' room in from both sides.
class _ListRule extends CustomPainter {
  const _ListRule(this.color, this.start);

  final Color color;
  final double start;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTRB(start, size.height - 1, size.width - start, size.height),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_ListRule old) => old.color != color || old.start != start;
}

// Which column a split view's choice is in use in.
enum _Column { side, list, page }

class _Active extends InheritedWidget {
  const _Active({required this.active, this.use, required super.child});

  final bool active;

  /// With a Mac's sizes puts this column in use, for a row in it that a click chooses without the keyboard coming to it.
  final VoidCallback? use;

  @override
  bool updateShouldNotify(_Active old) => old.active != active;
}

/// Puts the column at [context] in use as a row in it is clicked that doesn't take the keyboard. Only with a Mac's sizes, in a column of
/// choices.
void useColumn(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_Active>()?.use?.call();

// The head of a sidebar. Its keys, and the menus they open, choose no place: the keyboard on them never puts the chosen place in the accent,
// as an iPad's sidebar keeps it grey while the menu of More in its head is open and after it shuts (as Files does).
class _SideHead extends StatelessWidget {
  const _SideHead({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

// A column: whether it is the one in use, how it becomes that, and its place in Tab's way, which goes through the sidebar, then the list, then
// the page (that runs on under the sidebar's glass, so where they lie can't order them).
class _OneColumn extends StatelessWidget {
  const _OneColumn({
    required this.which,
    required this.active,
    required this.claim,
    required this.taps,
    this.desk = false,
    this.onHead,
    required this.child,
  });

  final _Column which;
  final bool active, taps, desk;
  final VoidCallback claim;
  final VoidCallback? onHead;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Active(
    active: active,
    use: desk && taps ? claim : null,
    child: _Claim(
      taps: taps,
      desk: desk,
      claim: claim,
      onHead: onHead,
      child: FocusTraversalOrder(
        order: NumericFocusOrder(which.index.toDouble()),
        child: PageOrder(child: child),
      ),
    ),
  );
}

// Takes the use for its column when the keyboard's focus comes into it or, with [taps], when a finger taps in it. On a key of a sidebar's
// head the keyboard is [onHead] instead.
//
// With a Mac's sizes ([desk]) the column in use is the one that has the keyboard, however it came there, as a Mac's list is in the accent for
// as long. A click on a button, or on what opens a menu, leaves it where it is.
class _Claim extends StatefulWidget {
  const _Claim({
    required this.claim,
    required this.taps,
    required this.desk,
    this.onHead,
    required this.child,
  });

  final VoidCallback claim;
  final VoidCallback? onHead;
  final bool taps, desk;
  final Widget child;

  @override
  State<_Claim> createState() => _ClaimState();
}

class _ClaimState extends State<_Claim> {
  Offset? _down;
  final _column = FocusNode(
    debugLabel: 'GlassSplitView column',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _keys = hearKeys();

  // The presses anywhere, counted, and which of them went down in this column: the window's routes hear a press after the column does.
  static int _presses = 0, _hearers = 0;
  int _pressed = -1;
  static void _counts(PointerEvent event) {
    if (event is PointerDownEvent) _presses++;
  }

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_moved);
    if (_hearers++ == 0) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_counts);
    }
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_moved);
    if (--_hearers == 0) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_counts);
    }
    _keys.dispose();
    _column.dispose();
    super.dispose();
  }

  // The keyboard coming to the column takes it, wherever in it it goes, after a key or a press in it, but not on a key of a sidebar's head or
  // in a menu that opens from one. Given back to what had it before after a press elsewhere, as a menu that a click shuts does, it is no key
  // coming to the column. A Mac's menu has the keys while it is open, and the list under it keeps its accent.
  void _moved() {
    final now = FocusManager.instance.primaryFocus;
    if (now == null ||
        !now.ancestors.contains(_column) ||
        _inMenu(now) ||
        !widget.desk && !_keys.value && _pressed != _presses - 1) {
      return;
    }
    if (now.context?.findAncestorWidgetOfExactType<_SideHead>() == null) {
      widget.claim();
    } else {
      widget.onHead?.call();
    }
  }

  static bool _inMenu(FocusNode node) =>
      node.context?.findAncestorWidgetOfExactType<DeskMenu>() != null;

  void _tapped() {
    if (!widget.desk) return widget.claim();
    // The keyboard moves after the press: a list clicked has it in the next frame, and a button leaves it in the column that had it.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final now = FocusManager.instance.primaryFocus;
        if (!mounted || now == null || _inMenu(now)) return;
        final there = now is FocusScopeNode
            ? null
            : now.context?.findAncestorStateOfType<_ClaimState>();
        if (there == null || there == this) widget.claim();
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      _pressed = _presses;
      if (widget.taps) _down = e.position;
    },
    onPointerUp: (e) {
      if (_down case final down?
          when (e.position - down).distance < kTouchSlop) {
        _tapped();
      }
      _down = null;
    },
    onPointerCancel: (_) => _down = null,
    child: Focus(
      focusNode: _column,
      includeSemantics: false,
      child: widget.child,
    ),
  );
}

// The page column's own place for the keyboard. The column is a node of its own to assistive technology, so what the page says (its title,
// a heading) stays in it and a page coming in leaves the sidebar's nodes as they are; while this holds the keyboard, and only then, the
// column says it has it, so a browser's own focus goes with it and Tab goes on from there, never resting on it (it is off Tab's way).
class _PageKeys extends StatelessWidget {
  const _PageKeys({
    required this.node,
    required this.onKeyEvent,
    required this.child,
  });

  final FocusNode node;
  final FocusOnKeyEventCallback onKeyEvent;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: node,
    includeSemantics: false,
    onKeyEvent: onKeyEvent,
    child: ListenableBuilder(
      listenable: node,
      builder: (context, child) => Semantics(
        container: true,
        explicitChildNodes: true,
        focused: node.hasPrimaryFocus ? true : null,
        child: child,
      ),
      child: child,
    ),
  );
}

/// Which columns of a [GlassSplitView] show.
enum GlassSplitColumns {
  /// As iPadOS chooses for the screen: in landscape all of them. Upright the sidebar and the page, or, where there is a list between them,
  /// the list and the page, a small iPad's page alone. A sidebar of tabs starts hidden upright. In a window too narrow for all of them they are
  /// as upright.
  ///
  /// On a desktop all of them while they fit, whatever the window's height: with a list from 804 points, which leaves the page 320 beside a
  /// sidebar of its least width, [GlassSplitView.minSidebarWidth]. In a narrower window the sidebar goes by itself and comes back with the
  /// room, as a Mac's does, unless it was hidden by hand. A sidebar and a page alone fit in every window that isn't a stack, from 600.
  automatic,

  /// The sidebar, the list and the page.
  all,

  /// The list and the page; with two columns, the sidebar and the page.
  doubleColumn,

  /// The page alone.
  detailOnly,
}

// The split view's way to hide its sidebar, for the sidebar's head.
class _SplitScope extends InheritedWidget {
  const _SplitScope({
    required this.tabs,
    required this.hide,
    required this.hideLabel,
    this.toggled = false,
    this.toPage,
    this.tapped,
    this.chose,
    this.desk,
    required super.child,
  });

  // Whether it is the split view of an app's tabs.
  final bool tabs;

  final VoidCallback? hide;
  final String? hideLabel;

  // Whether the split view's own Show Sidebar and Hide Sidebar stands at the start of the sidebar's head, as on a desktop.
  final bool toggled;

  static bool toggledOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplitScope>()?.toggled ??
      false;

  // Gives the keyboard to the page.
  final VoidCallback? toPage;

  // Says a tap chose a place: the keyboard it gives the sidebar doesn't make it the column in use.
  final VoidCallback? tapped;

  static bool? tabsOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SplitScope>()?.tabs;

  static VoidCallback? toPageOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SplitScope>()?.toPage;

  static VoidCallback? tappedOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SplitScope>()?.tapped;

  // Says a place was chosen, by a tap or a key: a sidebar over the page goes.
  final VoidCallback? chose;

  static VoidCallback? choseOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SplitScope>()?.chose;

  // Says whether the sidebar has a desktop's rows, and so its width.
  final ValueChanged<bool>? desk;

  static ValueChanged<bool>? deskOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SplitScope>()?.desk;

  static VoidCallback? hideOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplitScope>()?.hide;

  static String hideLabelOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SplitScope>()?.hideLabel ??
      BuiltInWords.of(context).hideSidebar;

  @override
  bool updateShouldNotify(_SplitScope old) =>
      old.hide != hide ||
      old.hideLabel != hideLabel ||
      old.toggled != toggled ||
      old.toPage != toPage ||
      old.tapped != tapped ||
      old.chose != chose;
}

// Apple's columns come and go side by side, upright too, the page narrowing as they come (never over the page, never a
// shade on it). They slide in about a third of a second, quickest at first: the sidebar's edge 13, 38, 64, 81, 91 and 96 percent of the way
// 22, 58, 105, 155, 205 and 255 ms after it starts to go, the inspector's 37, 62, 80 and 90 percent at 50, 100, 150 and 200 ms.
const _columnsMove = Duration(milliseconds: 350);

// A Mac's sidebar slides out past the window's edge at its full size, and back, in a quarter of a second, eased in and out (cubic .42, 0, .58,
// 1: a split view controller's sidebar on macOS 27, filmed), the page's edge on the sidebar's all the way.
const _deskMove = Duration(milliseconds: 250);

/// The columns of an iPad app side by side, as iPadOS's split view lays them out: a [GlassSidebar] at the start, an optional list, and the
/// page.
///
/// Beside the sidebar alone the page goes on under its glass, and its [MediaQueryData.padding] grows at the start by the sidebar's width, as a
/// safe area does: read it in the page's own context (a widget of its own, or a [Builder]), not one above the split view. Beside the list
/// the page starts after it, and the list is plain. Where a column is
/// hidden, the first bar that can bring it back starts with Show Sidebar: the list's [GlassNavigationBar] when the list shows, else the
/// page's; a sidebar of tabs ([GlassSplitView.tabs]) leaves it to a [GlassTabBar.strip] instead. The sidebar's head ends with Hide Sidebar. Columns slide in and out beside the page, which narrows and widens with them.
///
/// On a desktop the sidebar slides out past the window's edge at its full size and back, as a Mac's does, in a quarter of a second, the
/// columns beside it on its edge. Show Sidebar and Hide Sidebar are then one button of the split view's own that stays where the first bar
/// has Show Sidebar, open or closed, the sidebar going under it; the bars' buttons and titles keep off it, and a group of a bar's with a
/// [GlassBarItem.sidebar] alone gives way to it.
///
/// The sidebar's edge can be dragged there, between [minSidebarWidth] and [maxSidebarWidth]. Dragged well past the least the sidebar folds
/// away, and in the same drag it comes back. Tab reaches the edge after the sidebar, and the arrow keys move it.
///
/// On a narrow screen, under 600 points wide, the columns are a stack, as on an iPhone: the sidebar first, an inset list under its title,
/// then the list and the page, each brought up over the one before by a choice there ([showNext]) and taken back by Back at the start of its
/// bar, by a swipe from the leading edge, or by the system's back. A sidebar of tabs leaves the page alone there, its [GlassTabBar] taking the
/// places. Needs a [GlassScope] above it.
///
/// Under 1,024 points wide a sidebar of tabs comes over the page instead, as an iPad's does there: Show Sidebar on its strip brings it out
/// of the strip's glass, a shade on the page, and Hide Sidebar, a tap on the shade or a place chosen sends it back into the strip.
///
/// ```dart
/// GlassSplitView(
///   sidebar: GlassSidebar<Box>(title: const Text('Mail'), sections: sections, value: box, onChanged: open),
///   detail: Mailbox(box),
/// )
/// ```
class GlassSplitView extends StatefulWidget {
  /// Creates a split view of [sidebar], [content] where there is one, and [detail].
  const GlassSplitView({
    super.key,
    required this.sidebar,
    this.content,
    required this.detail,
    this.columns = GlassSplitColumns.automatic,
    this.onColumnsChanged,
    this.showSidebarLabel,
    this.hideSidebarLabel,
    this.backLabel,
    this.sidebarWidth = _deskWide,
    this.minSidebarWidth = _deskLeast,
    this.maxSidebarWidth = _deskMost,
    this.onSidebarWidthChanged,
  }) : assert(minSidebarWidth > 0 && minSidebarWidth <= maxSidebarWidth),
       _tabs = false;

  /// Creates the split view of an app's tabs: [sidebar], a [GlassSidebar.tabs] or a widget of the app's own that builds one, beside [detail],
  /// the page of the tab chosen. A tab with a list of its own has it in its page, a [GlassSplitPage].
  ///
  /// On a narrow screen [detail] shows alone, its [GlassTabBar] taking the places. Under 1,024 points the sidebar comes over the page. While it
  /// is hidden, Show Sidebar is on the page's [GlassTabBar.strip].
  ///
  /// On a desktop, beside the page, the sidebar slides out past the window's edge at its full size and back, as a Mac's does, under one Show
  /// Sidebar and Hide Sidebar of the split view's own that stays where a page's [GlassNavigationBar] has Show Sidebar. A group of the bar's
  /// with a [GlassBarItem.sidebar] alone gives way to it, and the bar's title keeps off it.
  ///
  /// ```dart
  /// GlassSplitView.tabs(
  ///   sidebar: GlassSidebar<Tab>.tabs(sections: sections, value: tab, onChanged: open),
  ///   detail: TabPage(tab),
  /// )
  /// ```
  const GlassSplitView.tabs({
    super.key,
    required this.sidebar,
    required this.detail,
    this.columns = GlassSplitColumns.automatic,
    this.onColumnsChanged,
    this.showSidebarLabel,
    this.hideSidebarLabel,
    this.sidebarWidth = _deskWide,
    this.minSidebarWidth = _deskLeast,
    this.maxSidebarWidth = _deskMost,
    this.onSidebarWidthChanged,
  }) : assert(minSidebarWidth > 0 && minSidebarWidth <= maxSidebarWidth),
       content = null,
       backLabel = null,
       _tabs = true;

  // Whether the sidebar lists an app's tabs (GlassSplitView.tabs).
  final bool _tabs;

  /// The first column, mostly a [GlassSidebar], or one that builds it.
  final Widget sidebar;

  /// The list between the sidebar and the page; two columns when null. A split view of tabs has none: the tab with a list has a
  /// [GlassSplitPage] as its page.
  final Widget? content;

  /// The page.
  final Widget detail;

  /// Which columns show.
  final GlassSplitColumns columns;

  /// Called when Show Sidebar or Hide Sidebar change the columns; the split view follows them on its own as well.
  final ValueChanged<GlassSplitColumns>? onColumnsChanged;

  /// What a screen reader says for Show Sidebar; the words of the app's language when null.
  final String? showSidebarLabel;

  /// What a screen reader says for Hide Sidebar; the words of the app's language when null.
  final String? hideSidebarLabel;

  /// What a screen reader says for Back, which goes back a column where the columns are a stack; the word of the app's language when null.
  final String? backLabel;

  /// How wide the sidebar is with a Mac's sizes ([GlassDevice]) until its edge is dragged. A new width takes the place of the dragged one, so an
  /// app can give back what [onSidebarWidthChanged] told it. A double click on the edge makes a [GlassSidebar] as wide as the longest of its
  /// rows, and gives any other sidebar this width again.
  final double sidebarWidth;

  /// The least width the sidebar can be dragged to with a Mac's sizes. Past half of it the sidebar folds away.
  final double minSidebarWidth;

  /// The largest width the sidebar can be dragged to with a Mac's sizes. In a narrow window it is less: the page keeps some room.
  final double maxSidebarWidth;

  /// Called with the sidebar's new width as its edge is dragged or moved by a key.
  final ValueChanged<double>? onSidebarWidthChanged;

  /// Where the columns are a stack, on a narrow screen, brings up the column after the one at [context]: the list after the sidebar, the page
  /// after the list. A [GlassSidebar]'s places and a [GlassColumnList]'s rows do so once chosen; a column of the app's own calls this. Side
  /// by side it does nothing, the page being there already.
  static void showNext(BuildContext context) =>
      _Stacked.maybeOf(context)?.next?.call();

  /// Whether the column at [context] is the one in use: where a choice was made last (a tap in the sidebar or the list, or the keyboard's
  /// focus), else the first that shows. A choice shows in the accent there and in grey in the others, as iPadOS's do. True outside a split
  /// view.
  ///
  /// With a Mac's sizes it is the column that has the keyboard, as a Mac's list is in the accent for as long: a click on a button or a menu
  /// leaves it there. In a window that isn't in use none is ([GlassHost.windowActive]).
  static bool activeOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_Active>()?.active ?? true) &&
      !calmAt(context);

  @override
  State<GlassSplitView> createState() => _GlassSplitViewState();
}

class _GlassSplitViewState extends State<GlassSplitView>
    with TickerProviderStateMixin {
  late GlassSplitColumns _columns = widget.columns;
  // The column where a choice was made last.
  _Column? _chosen;
  // The page column's own place for the keyboard, off Tab's way: where a tab view's sidebar sends it once an arrow has chosen.
  final _pageKeys = FocusNode(
    debugLabel: 'GlassSplitView page',
    skipTraversal: true,
  );
  // While a tap in a tab view's sidebar gives it the keyboard: the page stays the column in use.
  bool _tapped = false;

  // Called just after the tapped place asks for the keyboard, so this ends once the keyboard has moved.
  void _tappedSide() {
    _tapped = true;
    if (_chosen != _Column.page) setState(() => _chosen = _Column.page);
    scheduleMicrotask(() => _tapped = false);
  }

  // How far the sidebar and the list are in.
  late final _side = AnimationController(vsync: this, duration: _columnsMove),
      _list = AnimationController(vsync: this, duration: _columnsMove);
  late final _sideIn = CurvedAnimation(
    parent: _side,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic.flipped,
  );
  late final _listIn = CurvedAnimation(
    parent: _list,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic.flipped,
  );
  bool _placed = false;
  // Whether the columns have stood side by side: narrowed after that, the stack starts on the page.
  bool _wide = false;
  // Whether the sidebar had room beside the page in the window as it was last seen, and whether the columns were a stack.
  bool? _roomy;
  bool _wasStack = false;
  final _stack = GlobalKey<NavigatorState>();
  // The list's and the page's own: they keep their state as the window goes under 600 points and back, where they stand in the stack, and a
  // page beside tabs alone. One that the stack brings up anew gets a new key, as the one before may still be on its way out.
  final _own = {for (final column in _Column.values) column: GlobalKey()};

  bool get _three => widget.content != null;

  // Whether a sidebar that a widget of the app's own builds has a desktop's rows, as it said when it was last built, and whether the columns
  // are laid out for them.
  bool? _desk;
  bool _deskShown = false;

  // It is heard while the columns are built, so the width follows in the next frame.
  void _deskSaid(bool desk) {
    if (desk == _deskShown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _desk = desk);
      // A tab view's sidebar goes the desktop's way or an iPad's by its rows.
      _aim();
    });
  }

  // Under 1,024 points a sidebar of tabs comes out over the page and goes back: how far it has come out, how far it has gone back, whether
  // it is coming out (or out), and where its strip lies.
  late final _out = AnimationController(vsync: this, duration: _overOpen)
    ..addListener(_follow);
  late final _back = AnimationController(
    vsync: this,
    duration: _overClose,
    value: 1,
  )..addListener(_follow);
  bool _outward = false;
  final _source = StripSource();
  // A second tap on its way turns it round from where it is: what showed then, blended into the way back (or out) as this runs.
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  ({double slide, double foot, double shade, double page})? _shown, _turnFrom;
  // On a desktop a sidebar of tabs beside the page slides out past the window's edge at its full size and back, as a Mac's does: how far out
  // it is going from and to, and where its own Show Sidebar and Hide Sidebar ends (SidebarToggle).
  late final _slide = AnimationController(
    vsync: this,
    duration: _deskMove,
    value: 1,
  );
  double _slideFrom = 0, _slideTo = 0, _toggleEnd = 0;
  // Whether it last went the desktop's way.
  bool _slides = false;

  // The width the sidebar's edge was dragged to. While the edge is held: where the pointer has it, and the width and the columns before.
  double? _dragged;
  double _edgeAt = 0;
  ({double wide, GlassSplitColumns columns})? _held;

  (double, double) _sideRange(double window) {
    final least = widget.minSidebarWidth,
        room = window - (_three ? _listWide : 0) - _pageLeast;
    return (least, math.max(least, math.min(widget.maxSidebarWidth, room)));
  }

  double _deskSideOf(double window) {
    final (least, most) = _sideRange(window);
    return clampDouble(_dragged ?? widget.sidebarWidth, least, most);
  }

  // How wide the sidebar, now [wide], is with all the words of the rows its list has built; null where it is no [GlassSidebar].
  double? _sideFits(double wide) {
    double? fits;
    void measure(RenderObject it) {
      if (it is! RenderSliverMultiBoxAdaptor) return it.visitChildren(measure);
      for (var row = it.firstChild; row != null; row = it.childAfter(row)) {
        final own = row.getMaxIntrinsicWidth(double.infinity);
        fits = math.max(fits ?? 0, own + wide - row.size.width);
      }
    }

    void find(Element element) {
      if (element.widget is GlassSidebar) {
        measure(element.findRenderObject()!);
      } else if (fits == null) {
        element.visitChildElements(find);
      }
    }

    void side(Element element) => identical(element.widget, widget.sidebar)
        ? find(element)
        : element.visitChildElements(side);
    context.visitChildElements(side);
    return fits;
  }

  void _widen(double to, double window) {
    final was = _deskSideOf(window);
    final (least, most) = _sideRange(window);
    setState(() => _dragged = clampDouble(to, least, most));
    if (_dragged != was) widget.onSidebarWidthChanged?.call(_dragged!);
  }

  void _drag(double by, Size size) {
    final held = _held;
    if (held == null) return;
    _edgeAt += by;
    if (_shows(_columns, size).$1) {
      if (_edgeAt >= widget.minSidebarWidth / 2) {
        return _widen(_edgeAt, size.width);
      }
      // Shown again later, it is as wide as before.
      _widen(held.wide, size.width);
      _set(
        _three ? GlassSplitColumns.doubleColumn : GlassSplitColumns.detailOnly,
      );
    } else if (_edgeAt >= held.wide / 2) {
      _set(held.columns);
      _widen(_edgeAt, size.width);
    }
  }

  double get _slid =>
      _slideFrom +
      (_slideTo - _slideFrom) * Curves.easeInOut.transform(_slide.value);

  // Out, or back, from where it is: turned round on its way it takes the same quarter second for what is left, from rest, as a Mac's does.
  void _slideOut(bool out, {required bool now}) {
    final to = out ? 1.0 : 0.0;
    if (now) {
      _slideFrom = _slideTo = to;
      _slide.value = 1;
    } else if (to != _slideTo) {
      _slideFrom = _slid;
      _slideTo = to;
      _slide.forward(from: 0);
    }
  }

  // Whether the sidebar has a desktop's rows: as the sizes here have it, or as a widget round it said.
  bool _deskRows(BuildContext context) =>
      (widget.sidebar is GlassSidebar ? null : _desk) ?? macSizesAt(context);

  // Whether a sidebar of tabs last came over the page rather than beside it.
  bool _wasOver = false;
  // Over the page the sidebar is a place of its own for the keyboard, which it takes as it comes: Tab goes round in it and Escape sends it
  // back. Going back, the keyboard goes to Show Sidebar after a key or with a screen reader, else to the page: what held it before, and
  // whether a key was pressed after a pointer last pressed.
  final _overKeys = FocusScopeNode(
    debugLabel: 'GlassSplitView sidebar over the page',
  );
  FocusNode? _from;
  bool _keys = false, _hooked = false;

  // Whether a sidebar of tabs comes over the page on this screen rather than beside it.
  bool _overs(Size size) =>
      widget._tabs && size.width >= 600 && size.width < _overWide;

  // Whether the sidebar lies over the page: coming, out or going.
  bool get _over => _outward || _back.value < 1;

  // Whether it is out and has come to rest.
  bool get _atRest => _outward && _out.value == 1 && _turn.value == 1;

  void _follow() => _source.hidden = _over;

  void _come(bool now) {
    final turning = !now && _back.isAnimating;
    _outward = true;
    // The strip's names as they show now, carried on the glass as they fade.
    _source.takeWords(MediaQuery.devicePixelRatioOf(context));
    if (now) {
      _out.value = 1;
    } else {
      _out.forward(
        from: turning
            ? _when(true, _reach(false, _back.value * _closeMs)) / _openMs
            : 0,
      );
      if (turning) _turnBack();
    }
    _follow();
  }

  void _go(bool now) {
    final turning = !now && _outward && _out.isAnimating;
    _outward = false;
    // The strip's names as they are now (a place chosen meanwhile is chosen there too), brought back on the glass; a strip that comes back with
    // it, as one beside the page does, once it is painted.
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (!_source.takeWords(ratio)) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => _source.takeWords(ratio),
      );
    }
    if (now) {
      _back.value = 1;
    } else {
      _back.forward(
        from: turning
            ? _when(false, _reach(true, _out.value * _openMs)) / _closeMs
            : 0,
      );
      if (turning) _turnBack();
    }
    _follow();
    _hook(false);
  }

  void _turnBack() {
    _turnFrom = _shown;
    _turn.forward(from: 0);
  }

  static final _openMs = _overOpen.inMilliseconds.toDouble(),
      _closeMs = _overClose.inMilliseconds.toDouble();

  // How far the strip's glass has slid to the corner: going out, after 10 ms it eases off as an iPad's does; going back, it waits for the foot.
  static double _slideAt(bool outward, double ms) => outward
      ? _still(36, (ms - 10) / 1000)
      : 1 - Curves.easeInOutCubic.transform(((ms - 150) / 120).clamp(0.0, 1.0));

  static double _footAt(bool outward, double ms) =>
      outward ? _still(18, (ms - 115) / 1000) : 1 - _still(30, ms / 1000);

  // How far out it is [ms] into its way out or back, its glass's slide and its foot alike.
  static double _reach(bool outward, double ms) =>
      (_slideAt(outward, ms) + _footAt(outward, ms)) / 2;

  // When on its way out (or back) it is as far out as [reach].
  static double _when(bool outward, double reach) {
    var lo = 0.0, hi = outward ? _openMs : _closeMs;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      (_reach(outward, mid) < reach) == outward ? lo = mid : hi = mid;
    }
    return (lo + hi) / 2;
  }

  bool _key(KeyEvent event) {
    _keys = true;
    return false;
  }

  void _pointer(PointerEvent event) {
    if (event is PointerDownEvent) _keys = false;
  }

  void _hook(bool on) {
    if (on == _hooked) return;
    _hooked = on;
    if (on) {
      HardwareKeyboard.instance.addHandler(_key);
      GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    } else {
      HardwareKeyboard.instance.removeHandler(_key);
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    }
  }

  void _enter() {
    _from = FocusManager.instance.primaryFocus;
    _keys = false;
    _hook(true);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && _outward ? _overKeys.requestFocus() : null,
    );
  }

  void _leave() {
    final keys = _keys || SemanticsBinding.instance.semanticsEnabled,
        show = _source.button ?? _from;
    _from = null;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _outward) return;
      if (keys &&
          show != null &&
          show.context != null &&
          show.canRequestFocus) {
        show.requestFocus();
        // On the web with a screen reader's tree on, the browser drops it as the sidebar's part of the tree goes: once more after that.
        return settleFocus(
          node: show,
          busy: () => _over,
          alive: () => mounted && !_outward,
        );
      }
      if (_overKeys.hasFocus) _pageKeys.requestFocus();
    });
  }

  static double _still(double stiff, double seconds) =>
      seconds <= 0 ? 0 : 1 - (1 + stiff * seconds) * math.exp(-stiff * seconds);

  // The sidebar over the page as it comes and goes, now.
  _Morph _overAt(MediaQueryData media, bool rtl, double wide) {
    final size = media.size;
    // The strip's glass in the sidebar's place; with no strip there, Show Sidebar's circle at the start of a bar.
    var from = Rect.fromLTWH(
      rtl ? wide - _tabsEnd - _tabsKey : _tabsEnd,
      media.padding.top + (media.padding.top > 0 ? _tabsButton : _tabsBare),
      _tabsKey,
      _tabsKey,
    );
    final box = context.findRenderObject(), seen = _source.rect;
    if (box is RenderBox && box.hasSize && seen != null) {
      from =
          (box.globalToLocal(seen.topLeft) -
              Offset(rtl ? size.width - wide : 0, 0)) &
          seen.size;
    }
    final out = _outward,
        controller = out ? _out : _back,
        ms = controller.value * (out ? _openMs : _closeMs),
        done = controller.value == 1;
    var slide = done ? (out ? 1.0 : 0.0) : _slideAt(out, ms),
        foot = done ? (out ? 1.0 : 0.0) : _footAt(out, ms),
        // The page's shade: going out, half at 70 ms and all but whole at 270, as an iPad's; going back, a little quicker.
        shade = done
            ? (out ? 1.0 : 0.0)
            : out
            ? _still(24, ms / 1000)
            : 1 - _still(26, ms / 1000),
        // Beside it, the page moves aside from the start, all but there at 190 ms, and back as the glass goes.
        page = done
            ? (out ? 1.0 : 0.0)
            : out
            ? _still(20, ms / 1000)
            : 1 - _still(24, ms / 1000);
    final turnFrom = _turnFrom;
    if (turnFrom != null && _turn.value < 1) {
      final t = Curves.easeOutCubic.transform(_turn.value);
      double mix(double a, double b) => a + (b - a) * t;
      slide = mix(turnFrom.slide, slide);
      foot = mix(turnFrom.foot, foot);
      shade = mix(turnFrom.shade, shade);
      page = mix(turnFrom.page, page);
    }
    _shown = (slide: slide, foot: foot, shade: shade, page: page);
    final whole = rtl
        ? Rect.fromLTRB(0, -40, wide + 40, size.height + 40)
        : Rect.fromLTRB(-40, -40, wide, size.height + 40);
    final slid = Rect.lerp(
      from,
      Rect.fromLTRB(0, from.top, wide, from.bottom),
      slide,
    )!;
    // What shows on it goes by where the glass is, either way: the strip's names while it lies along the strip, Hide Sidebar as it reaches
    // the corner, taking over from the names, and the places as its foot comes down; so a turn on the way never shows two at once.
    final named = (1 - slide / .95).clamp(0.0, 1.0),
        places = Curves.easeOut.transform(((foot - .1) / .65).clamp(0.0, 1.0));
    return _Morph(
      slide: slide,
      from: from,
      glass: Rect.lerp(slid, whole, foot)!,
      round: from.height / 2 * (1 - foot),
      tone: foot,
      shade: shade,
      head: ((slide - .55) / .3).clamp(0.0, 1.0),
      places: places,
      blur: 8 * (1 - places),
      named: named,
      namesBlur: Soft.points(8 * (1 - named)),
      page: page,
    );
  }

  // Whether the sidebar has room beside the page. On a desktop it folds without it and comes back with it, whatever the window's height, as a
  // Mac's does once its columns no longer fit. In a window of an iPad without it the columns are those of an upright one as wide.
  bool _roomFor(Size size) {
    final side = _deskRows(context)
        ? widget.minSidebarWidth
        : _three
        ? _sideNarrow
        : _sideWide;
    return size.width - (_three ? _listWide : 0) - side >= _pageLeast;
  }

  // Which columns show for these columns on this screen: the sidebar, the list.
  (bool, bool) _shows(GlassSplitColumns columns, Size size) =>
      switch (columns) {
        GlassSplitColumns.automatic when !_overs(size) && _deskRows(context) =>
          (_roomFor(size), _three),
        GlassSplitColumns.automatic when widget._tabs =>
          size.width >= size.height && !_overs(size)
              ? (true, _three)
              : (false, false),
        GlassSplitColumns.automatic
            when size.width >= size.height && _roomFor(size) =>
          (true, _three),
        GlassSplitColumns.automatic => (
          !_three && size.width >= _sideUpright,
          _three && size.width >= _listUpright,
        ),
        GlassSplitColumns.all => (true, _three),
        GlassSplitColumns.doubleColumn => (!_three, _three),
        GlassSplitColumns.detailOnly => (false, false),
      };

  void _aim() {
    final size = MediaQuery.sizeOf(context);
    final (side, list) = _shows(_columns, size);
    if (_overs(size)) {
      // Over the page it never stands beside it.
      if (_side.value != 0) _side.value = 0;
      final switched = !_wasOver;
      _wasOver = true;
      if (side != _outward) {
        final now = !_placed || Moves.of(context) == Moves.none || switched;
        side ? _come(now) : _go(now);
        if (_placed) side ? _enter() : _leave();
      } else if (switched && !_outward && _over) {
        _go(true);
      }
      _placed = true;
      return;
    }
    if (widget._tabs && _deskRows(context)) {
      // On a desktop it slides out past the window's edge and back beside the page, as a Mac's does; from over the page, or where its rows
      // have just become a desktop's, it is there at once. The iPad's way keeps up with it at rest, for rows that turn back.
      final switched = _wasOver || !_slides;
      _wasOver = false;
      _slides = true;
      _outward = side;
      _out.value = 1;
      _back.value = 1;
      _turn.value = 1;
      _hook(false);
      _slideOut(
        side,
        now:
            !_placed ||
            Moves.of(context) == Moves.none ||
            switched ||
            _held != null,
      );
      _side.value = side ? 1 : 0;
      if (!_placed || Moves.of(context) == Moves.none) {
        _list.value = list ? 1 : 0;
      } else {
        list ? _list.forward() : _list.reverse();
      }
      _placed = true;
      return;
    }
    if (widget._tabs) {
      // Beside the page a sidebar of tabs grows out of the strip too, as an iPad's does from 1,024 points, with no shade on the page, which
      // moves aside as it comes; from over the page it is there at once.
      final switched = _wasOver;
      _wasOver = false;
      _slides = false;
      if (side != _outward) {
        side
            ? _come(!_placed || Moves.of(context) == Moves.none || switched)
            : _go(!_placed || Moves.of(context) == Moves.none || switched);
      } else if (switched && !_outward && _over) {
        _go(true);
      }
      // What the desktop's way keeps up with, for rows that turn into a desktop's.
      _slideOut(_outward, now: true);
      _side.value = side ? 1 : 0;
      if (!_placed || Moves.of(context) == Moves.none) {
        _list.value = list ? 1 : 0;
      } else {
        list ? _list.forward() : _list.reverse();
      }
      _placed = true;
      return;
    }
    if (_over) _go(true);
    // Out of the stack the list is there at once and keeps its state; the sidebar comes in beside it.
    if (_wasStack && size.width >= 600) _list.value = list ? 1 : 0;
    _wasStack = size.width < 600;
    // On a desktop the sidebar slides out and back as a Mac's, as a tab view's does; the iPad's way keeps up with it at rest, and it with the
    // iPad's, for rows that turn.
    final slides = _deskRows(context), switched = slides != _slides;
    _slides = slides;
    if (!_placed || Moves.of(context) == Moves.none) {
      _side.value = side ? 1 : 0;
      _slideOut(side, now: true);
      _list.value = list ? 1 : 0;
      _placed = true;
      return;
    }
    if (slides) {
      _side.value = side ? 1 : 0;
      _slideOut(side, now: switched || _held != null);
    } else {
      side ? _side.forward() : _side.reverse();
      _slideOut(side, now: true);
    }
    list ? _list.forward() : _list.reverse();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Shown by hand, it folds and comes back by itself again once the window has passed the width where it does; hidden by hand it stays away.
    final roomy = _roomFor(MediaQuery.sizeOf(context));
    if (roomy != _roomy) {
      if (_roomy != null &&
          widget.columns == GlassSplitColumns.automatic &&
          _columns == GlassSplitColumns.all &&
          _deskRows(context)) {
        _columns = GlassSplitColumns.automatic;
      }
      _roomy = roomy;
    }
    _aim();
  }

  @override
  void didUpdateWidget(GlassSplitView old) {
    super.didUpdateWidget(old);
    if (old.columns != widget.columns) _columns = widget.columns;
    if (old.sidebarWidth != widget.sidebarWidth) _dragged = null;
    // A list that comes with another page is at its place at once, as the page beside it is; it moves only where the columns come and go.
    if ((old.content != null) != _three) {
      _list.value = _shows(_columns, MediaQuery.sizeOf(context)).$2 ? 1 : 0;
    }
    _aim();
  }

  @override
  void dispose() {
    _sideIn.dispose();
    _listIn.dispose();
    _side.dispose();
    _list.dispose();
    _out.dispose();
    _back.dispose();
    _turn.dispose();
    _slide.dispose();
    _source.dispose();
    _hook(false);
    _overKeys.dispose();
    _pageKeys.dispose();
    super.dispose();
  }

  // While the page column itself holds the keyboard, as once a tab view's sidebar has handed it over, up and down change nothing, as on an
  // iPad (the page stays where it is); Tab goes on into the page and Shift-Tab back to the sidebar.
  KeyEventResult _pageKey(FocusNode node, KeyEvent event) {
    final arrow =
        event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.arrowUp;
    return node.hasPrimaryFocus && arrow && event is! KeyUpEvent
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  // The keyboard has gone from a sidebar's places to a key of its head, or to its toggle: the chosen place is grey, as a Mac's list is once
  // the keyboard has left it.
  void _offSide() {
    if (_chosen == _Column.side) _claimed(_Column.page);
  }

  void _claimed(_Column column) {
    if (_chosen != column) setState(() => _chosen = column);
  }

  void _set(GlassSplitColumns columns) {
    widget.onColumnsChanged?.call(columns);
    setState(() => _columns = columns);
    _aim();
  }

  // On a narrow screen the columns are a stack, as SwiftUI's split view on an iPhone: the sidebar first, the list
  // and the page each coming in over the one before from the trailing side on a [GlassPageRoute], which a finger takes back from the leading
  // edge. Narrowed from side by side it starts on the page, the columns before it under it.
  Widget _stacked() => _Columns(
    view: widget,
    child: NavigatorPopHandler<Object?>(
      // The system's back (Android's, a browser's) goes back a column first.
      onPopWithResult: (_) => _stack.currentState?.maybePop(),
      child: HeroControllerScope.none(
        child: Navigator(
          key: _stack,
          onGenerateInitialRoutes: (_, _) => [
            _columnRoute(_Column.side),
            if (_wide) ...[
              if (_three) _columnRoute(_Column.list),
              _columnRoute(_Column.page),
            ],
          ],
        ),
      ),
    ),
  );

  Route<void> _columnRoute(_Column column) {
    final own = _own[column];
    return GlassPageRoute<void>(
      builder: (context) => _StackedColumn(
        column: column,
        own: own!,
        next: switch (column) {
          _Column.side => () => _bringUp(_three ? _Column.list : _Column.page),
          _Column.list => () => _bringUp(_Column.page),
          _Column.page => null,
        },
      ),
    );
  }

  void _bringUp(_Column column) {
    _own[column] = GlobalKey();
    _stack.currentState?.push(_columnRoute(column));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final tabs = widget._tabs;
    // On a narrow screen a sidebar of tabs leaves the page alone, as a tab view on an iPhone, its tab bar taking the places; any other heads
    // a stack.
    if (media.size.width < 600) {
      return tabs
          ? KeyedSubtree(key: _own[_Column.page], child: widget.detail)
          // The stack's pages hide what was painted before them from a screen reader: only what is in here.
          : Semantics(
              container: true,
              explicitChildNodes: true,
              child: _stacked(),
            );
    }
    _wide = true;
    final (side, list) = _shows(_columns, media.size);
    // Show Sidebar on the list when it shows alone, else on the page; with three columns the page's brings the list back first.
    final showOnList = _three && list && !side
        ? () => _set(GlassSplitColumns.all)
        : null;
    final showOnPage = tabs || list || side
        ? null
        : () => _set(
            _three ? GlassSplitColumns.doubleColumn : GlassSplitColumns.all,
          );
    final hide = () => _set(
      _three ? GlassSplitColumns.doubleColumn : GlassSplitColumns.detailOnly,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl,
        own = widget.sidebar,
        desk = _deskRows(context),
        sideWide = desk
            ? _deskSideOf(media.size.width)
            : tabs
            ? _tabsWide
            : (_three ? _sideNarrow : _sideWide),
        over = _overs(media.size),
            // On a desktop beside the page it slides out and back as a Mac's, under its own Show Sidebar and Hide Sidebar in one place.
            slides =
            !over && desk;
    _deskShown = desk;
    EdgeInsets inset(double by) => media.padding.copyWith(
      left: rtl ? media.padding.left : media.padding.left + by,
      right: rtl ? media.padding.right + by : media.padding.right,
    );
    // The column in use (a choice in the sidebar or the list takes it, a tap on the page leaves it). A sidebar of tabs leaves it to the
    // page until it is used (its chosen place grey at launch).
    final using = switch (_chosen) {
      _Column.side when side => _Column.side,
      _Column.list when list => _Column.list,
      _Column.page => _Column.page,
      _ => side && !tabs ? _Column.side : (list ? _Column.list : _Column.page),
    };
    Widget column(_Column which, Widget child) => _OneColumn(
      which: which,
      active: using == which,
      // A tap in a tab view's sidebar leaves the page in use; the keyboard coming to it by Tab or Shift-Tab takes it.
      taps: which == _Column.list || (which == _Column.side && !tabs),
      desk: desk,
      claim: () {
        if (which == _Column.side && _tapped) return;
        _claimed(which);
      },
      onHead: tabs || desk ? _offSide : null,
      child: child,
    );
    // Where the split view's own Show Sidebar ends, from the start of the page's column, is known in the frame.
    Widget page(double? toggle) => column(
      _Column.page,
      _PageKeys(
        node: _pageKeys,
        onKeyEvent: _pageKey,
        child: SplitBarScope(
          // On a desktop the split view's own Show Sidebar stands where this would.
          show: slides ? null : showOnPage,
          showLabel: widget.showSidebarLabel,
          toggle: toggle,
          child: _Around(
            using: switch (_chosen) {
              _Column.side when side => _Column.side,
              _Column.page => _Column.page,
              _ => _Column.list,
            },
            claim: _claimed,
            desk: desk,
            child: KeyedSubtree(key: _own[_Column.page], child: widget.detail),
          ),
        ),
      ),
    );
    // The sidebar is something to tap all over, as an iPad's is: a tap in it beside its places is in it, so it closes what lies open on the
    // page and never reaches the page under its glass.
    final sidebar = column(
      _Column.side,
      // Its tint greys once what is presented over the app has come to rest, as an iPad's sidebar does.
      LateTint(
        child: Listener(
          behavior: HitTestBehavior.opaque,
          child: _SplitScope(
            tabs: tabs,
            // The sidebar's own Hide Sidebar turns it round on its way back, as the toggle it is.
            hide: slides
                ? null
                : tabs
                ? () =>
                      !_outward && _over ? _set(GlassSplitColumns.all) : hide()
                : hide,
            hideLabel: widget.hideSidebarLabel,
            toggled: slides,
            toPage: _pageKeys.requestFocus,
            // On a Mac a click gives a list the keyboard, and the chosen place is in the accent for it.
            tapped: desk ? null : _tappedSide,
            chose: over ? hide : null,
            desk: own is GlassSidebar ? null : _deskSaid,
            child: own,
          ),
        ),
      ),
    );
    Widget content(double? toggle) => column(
      _Column.list,
      SplitBarScope(
        show: slides ? null : showOnList,
        showLabel: widget.showSidebarLabel,
        desktopRows: desk,
        toggle: toggle,
        child: KeyedSubtree(key: _own[_Column.list], child: widget.content!),
      ),
    );
    return StripScope(
      source: _source,
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(requestFocusCallback: rawFocusInView),
        child: ListenableBuilder(
          listenable: Listenable.merge([
            _sideIn,
            _listIn,
            _out,
            _back,
            _turn,
            _slide,
          ]),
          builder: (context, _) {
            // Beside the page a sidebar of tabs grows out of the strip as it does over it, the page moving aside with it.
            final beside = tabs && !over && !slides && _over && !_atRest,
                wide = beside ? _overAt(media, rtl, sideWide) : null;
            final t = slides
                    ? _slid
                    : tabs && !over
                    ? (wide?.page ?? (_outward ? 1.0 : 0.0))
                    : _sideIn.value,
                u = _listIn.value,
                sideAt = -(1 - t) * sideWide,
                sideEnd = t * sideWide;
            final listAt = sideEnd - (1 - u) * _listWide,
                listEnd = sideEnd + u * _listWide;
            final out = over && _over,
                at = out ? _overAt(media, rtl, sideWide) : null;
            return Stack(
              children: [
                // Beside the sidebar alone the page goes on under its glass; beside the list it starts after it. One place in the tree for
                // both, so that a page keeps its state, and a fade it is in goes on, as a list comes or goes.
                PositionedDirectional(
                  start: _three ? listEnd : 0,
                  end: 0,
                  top: 0,
                  bottom: 0,
                  child: MediaQuery(
                    data: _three
                        ? media
                        : media.copyWith(padding: inset(sideEnd)),
                    child: ExcludeFocus(
                      excluding: !_three && over && _outward,
                      child: page(
                        slides ? _toggleEnd - (_three ? listEnd : 0) : null,
                      ),
                    ),
                  ),
                ),
                // The sidebar lies over the list's plain ground (25, 30, 33 over black).
                if (_three && listEnd > 0)
                  PositionedDirectional(
                    key: const ValueKey(_Column.list),
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: listEnd,
                    child: _Plain(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (u > 0)
                            PositionedDirectional(
                              start: listAt,
                              top: 0,
                              bottom: 0,
                              width: _listWide,
                              child: content(
                                slides ? _toggleEnd - listAt : null,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                if (t > 0 || wide != null)
                  PositionedDirectional(
                    key: const ValueKey(_Column.side),
                    start: tabs && !slides ? 0 : sideAt,
                    top: 0,
                    bottom: 0,
                    width: sideWide,
                    // What a toaster round the app shows stands in the middle of the page beside it.
                    child: RawToasterKeepClear(
                      edge: RawKeepClearEdge.start,
                      child: _SideMorph(
                        morph: wide,
                        words: _source.words,
                        strip: _source.glass,
                        child: sidebar,
                      ),
                    ),
                  ),
                // Over the page, a shade on it that a tap sends the sidebar back by.
                if (at != null) ...[
                  Positioned.fill(
                    child: BlockSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: hide,
                        child: CustomPaint(
                          painter: _PageShade(
                            media.platformBrightness == Brightness.dark
                                ? (page: .48, side: .48)
                                : (page: .2, side: .09),
                            at,
                            left: rtl ? media.size.width - sideWide : 0,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: sideWide,
                    child: _SideMorph(
                      morph: at,
                      over: true,
                      words: _source.words,
                      strip: _source.glass,
                      child: Shortcuts(
                        shortcuts: const {
                          SingleActivator(LogicalKeyboardKey.escape):
                              DismissIntent(),
                        },
                        child: Actions(
                          actions: {
                            DismissIntent: CallbackAction<DismissIntent>(
                              onInvoke: (_) {
                                hide();
                                return null;
                              },
                            ),
                          },
                          child: FocusScope(node: _overKeys, child: sidebar),
                        ),
                      ),
                    ),
                  ),
                ],
                if (slides && (_slideTo == 1 || _held != null))
                  PositionedDirectional(
                    key: const ValueKey('edge'),
                    start: sideEnd - _edgeBefore,
                    width: _edgeWide,
                    top: 0,
                    bottom: 0,
                    child: Focus(
                      canRequestFocus: false,
                      skipTraversal: true,
                      includeSemantics: false,
                      onFocusChange: (on) => on ? _offSide() : null,
                      child: _SideEdge(
                        wide: sideWide,
                        range: _sideRange(media.size.width),
                        held: _held != null,
                        onDown: () {
                          _edgeAt = sideWide;
                          setState(
                            () => _held = (wide: sideWide, columns: _columns),
                          );
                        },
                        onDrag: (by) => _drag(by, media.size),
                        onUp: () => setState(() => _held = null),
                        onMoved: (to) => _widen(to, media.size.width),
                        onFit: () => _widen(
                          _sideFits(sideWide) ?? widget.sidebarWidth,
                          media.size.width,
                        ),
                      ),
                    ),
                  ),
                // The pointer keeps its shape while a quick hand is ahead of the edge.
                if (_held != null)
                  Positioned.fill(
                    child: MouseRegion(
                      opaque: false,
                      cursor: _SideEdge.cursorOf(
                        sideWide,
                        _sideRange(media.size.width),
                        rtl,
                      ),
                    ),
                  ),
                // On a desktop Show Sidebar and Hide Sidebar are one button that stays where a page's bar has Show Sidebar, the sidebar
                // sliding out under it and back, as a Mac's; pressed on the way, it turns the sidebar round from where it is.
                if (slides)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    // It stands first in the window, and so in Tab's way.
                    child: FocusTraversalOrder(
                      order: const NumericFocusOrder(-1),
                      child: Focus(
                        canRequestFocus: false,
                        skipTraversal: true,
                        includeSemantics: false,
                        onFocusChange: (on) => on ? _offSide() : null,
                        child: SidebarToggle(
                          open: _slideTo == 1,
                          onPressed: _slideTo == 1
                              ? hide
                              : showOnList ??
                                    showOnPage ??
                                    () => _set(GlassSplitColumns.all),
                          label: _slideTo == 1
                              ? widget.hideSidebarLabel ??
                                    BuiltInWords.of(context).hideSidebar
                              : widget.showSidebarLabel ??
                                    BuiltInWords.of(context).showSidebar,
                          onEnd: (end) {
                            if (mounted && end != _toggleEnd) {
                              setState(() => _toggleEnd = end);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// The edge of a desktop's sidebar: dragged, moved by the arrow keys, and a slider to a screen reader. A double click fits it to its rows.
class _SideEdge extends StatelessWidget {
  const _SideEdge({
    required this.wide,
    required this.range,
    required this.held,
    required this.onDown,
    required this.onDrag,
    required this.onUp,
    required this.onMoved,
    required this.onFit,
  });

  final double wide;
  final (double, double) range;
  final bool held;
  final VoidCallback onDown, onUp, onFit;
  final ValueChanged<double> onDrag, onMoved;

  // Both ways, as a Mac's, also at the least width, where it still folds; at the largest only back.
  static MouseCursor cursorOf(double wide, (double, double) range, bool rtl) =>
      wide < range.$2
      ? SystemMouseCursors.resizeLeftRight
      : rtl
      ? SystemMouseCursors.resizeRight
      : SystemMouseCursors.resizeLeft;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      // Two fingers on a trackpad scroll what lies there.
      supportedDevices: const {
        PointerDeviceKind.mouse,
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      },
      onHorizontalDragStart: (_) => onDown(),
      onHorizontalDragUpdate: (details) =>
          onDrag(rtl ? -details.delta.dx : details.delta.dx),
      onHorizontalDragEnd: (_) => onUp(),
      onHorizontalDragCancel: held ? onUp : null,
      onDoubleTap: onFit,
      child: RawValueHandle(
        value: wide,
        min: range.$1,
        max: range.$2,
        step: _edgeStep,
        dragging: held,
        minimumSize: Size.zero,
        mouseCursor: cursorOf(wide, range, rtl),
        semanticLabel: RawWidgetsLocalizations.of(context).splitViewHandleLabel,
        onChanged: onMoved,
        builder: (context, states) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Ring(
            shown: states.contains(WidgetState.focused),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

// What a [GlassSplitPage] needs of the split view of tabs around it: which column is in use (its list until something else is), the way to
// make one that, and whether the sidebar has a desktop's rows.
class _Around extends InheritedWidget {
  const _Around({
    required this.using,
    required this.claim,
    required this.desk,
    required super.child,
  });

  final _Column using;
  final ValueChanged<_Column> claim;
  final bool desk;

  static _Around? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Around>();

  @override
  bool updateShouldNotify(_Around old) =>
      old.using != using || old.desk != desk;
}

/// The page of a tab that has a list: [content], the list, and beside it [detail], what is chosen there, as Mail has on an iPad.
///
/// It is the [GlassSplitView.detail] of a [GlassSplitView.tabs] while such a tab is chosen. List and page come and go as one, at once or in a
/// fade, however the app brings its tabs' pages in, and move aside together for the sidebar.
///
/// Use it from 1,024 points wide, where the sidebar stands beside the page. On a narrower window show the list as the tab's page, and what is
/// chosen over it.
///
/// ```dart
/// GlassSplitView.tabs(
///   sidebar: GlassSidebar<Tab>.tabs(sections: sections, value: tab, onChanged: open),
///   detail: tab == Tab.mail
///       ? GlassSplitPage(content: MailList(), detail: Message(open))
///       : TabPage(tab),
/// )
/// ```
class GlassSplitPage extends StatelessWidget {
  /// Creates a page of [content] and [detail] side by side.
  const GlassSplitPage({
    super.key,
    required this.content,
    required this.detail,
  });

  /// The list, 340 wide. On an iPad it has a plain ground of its own, white or black, which goes on under the sidebar; on a desktop it stands on
  /// the app's, as the page beside it does.
  final Widget content;

  /// What is chosen in the list.
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), safe = media.padding;
    final rtl = Directionality.of(context) == TextDirection.rtl,
        start = rtl ? safe.right : safe.left;
    final around = _Around.maybeOf(context),
        desk = around?.desk ?? macSizesAt(context),
        toggle = SplitBarScope.toggleOf(context);
    Widget column(_Column which, EdgeInsets padding, Widget child) =>
        MediaQuery(
          data: media.copyWith(padding: padding),
          child: _OneColumn(
            which: which,
            active: around == null || around.using == which,
            taps: which == _Column.list,
            desk: desk,
            claim: () => around?.claim(which),
            child: child,
          ),
        );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(requestFocusCallback: rawFocusInView),
      child: Stack(
        children: [
          PositionedDirectional(
            start: start + _listWide,
            end: 0,
            top: 0,
            bottom: 0,
            child: column(
              _Column.page,
              rtl ? safe.copyWith(right: 0) : safe.copyWith(left: 0),
              SplitBarScope.over(
                SplitBarScope.beyondOf(context),
                under: SplitBarScope.underOf(context),
                toggle: toggle == null ? null : toggle - start - _listWide,
                child: detail,
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: start + _listWide,
            child: _Plain(
              ground: !desk,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: start),
                child: column(
                  _Column.list,
                  safe.copyWith(left: 0, right: 0),
                  SplitBarScope(
                    show: null,
                    desktopRows: desk,
                    toggle: toggle == null ? null : toggle - start,
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// A moment of a sidebar of tabs growing out of its strip over the page, or going back into it: the strip's glass it grew from, where its own
// glass lies in its place and its corners, how much of the sidebar's own colour that has, how much of the shade lies on the page, how much its
// head and its places show and how blurred the places are, how much of the strip's names show on it and how blurred, and beside the page how
// far that has moved aside.
class _Morph {
  const _Morph({
    required this.slide,
    required this.from,
    required this.glass,
    required this.round,
    required this.tone,
    required this.shade,
    required this.head,
    required this.places,
    required this.blur,
    required this.named,
    required this.namesBlur,
    required this.page,
  });

  final Rect from, glass;
  final double slide, round, tone, shade, head, places, blur, named, namesBlur;

  // How far the page has moved aside, beside it.
  final double page;

  // Whether it stands at the screen's side from top to foot. Its edge has no rim there.
  bool get whole => slide >= 1 && tone >= 1;
}

// How far a sidebar of tabs over the page has grown out of its strip, with a picture of the strip's names; none beside the page.
class _SideMorph extends InheritedWidget {
  const _SideMorph({
    this.morph,
    this.over = false,
    this.words,
    this.strip,
    required super.child,
  });

  final _Morph? morph;

  // Whether it lies over the page: Hide Sidebar ends where its places do then.
  final bool over;
  final ({ui.Image image, Rect at})? words;

  // The strip's kind of glass and its tint.
  final ({GlassKind kind, Color? tint})? strip;

  static _SideMorph? of(BuildContext context) {
    final side = context.dependOnInheritedWidgetOfExactType<_SideMorph>();
    return side?.morph == null ? null : side;
  }

  @override
  bool updateShouldNotify(_SideMorph old) =>
      old.morph != morph ||
      old.over != over ||
      old.words != words ||
      old.strip != strip;
}

// The shade on the page under a sidebar over it. In light the glass of the sidebar sees a page with half of it, as Apple's.
class _PageShade extends CustomPainter {
  _PageShade(this.share, this.at, {required this.left});

  final ({double page, double side}) share;
  final _Morph at;
  // Where the sidebar's box starts.
  final double left;

  @override
  void paint(Canvas canvas, Size size) {
    final under = share.page + (share.side - share.page) * at.tone;
    Paint black(double share) =>
        Paint()..color = Color.fromRGBO(0, 0, 0, share * at.shade);
    if (under == share.page) {
      canvas.drawRect(Offset.zero & size, black(share.page));
      return;
    }
    final glass = RRect.fromRectAndRadius(
      at.glass.translate(left, 0).intersect(Offset.zero & size),
      Radius.circular(at.round),
    );
    canvas
      ..drawDRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.zero),
        glass,
        black(share.page),
      )
      ..drawRRect(glass, black(under));
  }

  @override
  bool shouldRepaint(_PageShade old) =>
      old.share != share || old.at != at || old.left != left;
}

// A part of a sidebar growing out of its strip or going back into it, its head or its places, as much of it as shows now.
class _Part extends StatelessWidget {
  const _Part({required this.head, required this.child});

  final bool head;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final morph = _SideMorph.of(context)?.morph;
    final blur = head ? 0.0 : Soft.points(morph?.blur ?? 0);
    return Opacity(
      opacity: morph == null ? 1 : (head ? morph.head : morph.places),
      child: ImageFiltered(
        enabled: blur > .05,
        imageFilter: Soft.filter(blur),
        child: child,
      ),
    );
  }
}

// Cuts what lies on a sidebar growing out of its strip to its glass.
class _MorphCut extends CustomClipper<RRect> {
  _MorphCut(this.glass, this.round);

  final Rect glass;
  final double round;

  @override
  RRect getClip(Size size) =>
      RRect.fromRectAndRadius(glass, Radius.circular(round));

  @override
  bool shouldReclip(_MorphCut old) => old.glass != glass || old.round != round;
}

// Where the strip's names lie on a sidebar's glass growing out of the strip: where they lay on the strip's, along it as far as the glass has
// narrowed, and as much smaller, no smaller than six tenths, in the middle of the strip's height at its top.
class _NamesPlace extends SingleChildLayoutDelegate {
  _NamesPlace(this.morph, this.at);

  final _Morph morph;
  final Rect at;

  double get _along => morph.glass.width / math.max(morph.from.width, 1);
  double get _scale => _along.clamp(.6, 1.0);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(at.size * _scale);

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    morph.glass.left + at.left * _along,
    morph.glass.top + at.top + at.height * (1 - _scale) / 2,
  );

  @override
  bool shouldRelayout(_NamesPlace old) => old.morph != morph || old.at != at;
}

// The split view as it is now, for the columns of its stack.
class _Columns extends InheritedWidget {
  const _Columns({required this.view, required super.child});

  final GlassSplitView view;

  @override
  bool updateShouldNotify(_Columns old) => old.view != view;
}

// Which column of a narrow split view's stack lies here, and how it brings up the one after it.
class _Stacked extends InheritedWidget {
  const _Stacked({
    required this.column,
    required this.next,
    required super.child,
  });

  final _Column column;

  // Brings up the column after this one; null on the page.
  final VoidCallback? next;

  // The stack's column around [context], where it is [column] when given.
  static _Stacked? maybeOf(BuildContext context, [_Column? column]) {
    final stacked = context.getInheritedWidgetOfExactType<_Stacked>();
    return column == null || stacked?.column == column ? stacked : null;
  }

  @override
  bool updateShouldNotify(_Stacked old) => false;
}

// A column of a narrow split view's stack, built from the split view as it is now: the sidebar, the list on its plain ground, or the page,
// the bars of the last two starting with Back.
class _StackedColumn extends StatelessWidget {
  const _StackedColumn({
    required this.column,
    required this.own,
    required this.next,
  });

  final _Column column;
  final GlobalKey own; // the list's or the page's state
  final VoidCallback? next;

  @override
  Widget build(BuildContext context) {
    final view = context.dependOnInheritedWidgetOfExactType<_Columns>()!.view,
        side = view.sidebar,
        next = this.next;
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final child = switch (column) {
      _Column.side => side,
      _Column.list => ColoredBox(
        color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        child: KeyedSubtree(
          key: own,
          child: view.content ?? const SizedBox.expand(),
        ),
      ),
      _Column.page => KeyedSubtree(key: own, child: view.detail),
    };
    return _Stacked(
      column: column,
      // Once: a second tap while the next column comes in brings up nothing more.
      next: next == null
          ? null
          : () {
              if (ModalRoute.isCurrentOf(context) ?? false) next();
            },
      child: column == _Column.side
          ? child
          : SplitBarScope(
              show: null,
              back: () => Navigator.maybePop(context),
              backLabel: view.backLabel,
              child: child,
            ),
    );
  }
}

// A sidebar at the foot of a narrow split view's stack, as SwiftUI's sidebar list is on an iPhone: its title large over an inset
// list on the grouped page, a card to a section, each place a row with its icon in the accent. The place whose page lies over it stays grey
// as a held row, and the grey goes as that page goes back, under a finger too.
class _StackedSidebar<T> extends StatefulWidget {
  const _StackedSidebar({required this.sidebar});

  final GlassSidebar<T> sidebar;

  @override
  State<_StackedSidebar<T>> createState() => _StackedSidebarState<T>();
}

class _StackedSidebarState<T> extends State<_StackedSidebar<T>> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.sidebar,
        title = side.title,
        choose = side.onChanged,
        next = _Stacked.maybeOf(context)?.next;
    final covered = ModalRoute.of(context)?.secondaryAnimation,
        accent = GlassScope.accentOf(context);
    // Apple's: the first card starts where the bar ends, 168 points down under a safe area of 62 with a large title (116 without); the gap a
    // section without a heading keeps over its card is taken in. Its cards are 16 points in, where a settings list's are 20; a place's icon
    // and words lie in them as a list row's do.
    final top =
        GlassNavigationBar.topOf(context) +
        GlassBarPlace.top.height +
        (title != null ? GlassNavigationBar.largeHeightOf(context) : 10) -
        17.5;
    Widget place(GlassSidebarItem<T> item) {
      final row = GlassListRow(
        leading: IconTheme.merge(
          data: IconThemeData(color: accent),
          child: item.icon,
        ),
        title: item.label,
        badge: item.badge,
        enabled: item.enabled,
        semanticLabel: item.semanticLabel,
        brightness: side.brightness,
        onTap: choose == null || !item.enabled
            ? null
            : () {
                choose(item.value);
                next?.call();
              },
      );
      return covered != null && item.value == side.value
          ? RowHeld(held: covered, child: row)
          : row;
    }

    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: side.semanticLabel,
            container: side.semanticLabel != null,
            child: GlassList(
              controller: _scroll,
              brightness: side.brightness,
              padding: EdgeInsets.only(
                top: top,
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                for (final section in side.sections)
                  GlassListSection(
                    header: section.title,
                    expanded: section.expanded,
                    onExpansionChanged: section.onExpansionChanged,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    brightness: side.brightness,
                    children: [for (final item in section.items) place(item)],
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: GlassNavigationBar(
            title: title,
            large: title != null,
            controller: _scroll,
            brightness: side.brightness,
            trailing: [
              if (side.actions.isNotEmpty)
                GlassButtonGroup(
                  brightness: side.brightness,
                  items: side.actions,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// A plain column, as the list beside the sidebar is: the page's colour, a hairline at its end.
class _Plain extends StatelessWidget {
  const _Plain({this.ground = true, required this.child});

  // Whether it has a ground of its own; else the app's shows.
  final bool ground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: BorderDirectional(
          end: BorderSide(
            color: dark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA),
            width: .5,
          ),
        ),
      ),
      child: ground
          ? ColoredBox(
              color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
              child: child,
            )
          : child,
    );
  }
}

/// Settings for what is chosen on a page, in a column of glass along the end of an iPad's screen, as iPadOS's inspector shows them; on a
/// narrow screen they come up on a [GlassSheet].
///
/// While [open], [child] makes room for it; it comes in from the end and goes back there. Where less than 320 points would be left of [child],
/// as on an upright iPad beside a sidebar, it lies over its end instead, on a shade that a tap closes it by; [child] stays as it is. Needs a
/// [GlassScope] and an [Overlay] above it.
///
/// ```dart
/// GlassInspector(
///   open: details,
///   onOpenChanged: (open) => setState(() => details = open),
///   inspector: PhotoDetails(photo),
///   child: PhotoPage(photo),
/// )
/// ```
class GlassInspector extends StatefulWidget {
  /// Creates an inspector of [inspector] beside [child].
  const GlassInspector({
    super.key,
    required this.open,
    this.onOpenChanged,
    required this.inspector,
    required this.child,
    this.brightness,
    this.semanticLabel,
  });

  /// Whether it shows.
  final bool open;

  /// Called when it is sent away: Escape, a tap beside it where it lies over the page, or a sheet pulled down.
  final ValueChanged<bool>? onOpenChanged;

  /// What it shows.
  final Widget inspector;

  /// The page beside it.
  final Widget child;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<GlassInspector> createState() => _GlassInspectorState();
}

class _GlassInspectorState extends State<GlassInspector>
    with TickerProviderStateMixin {
  late final _shown = AnimationController(
    vsync: this,
    duration: _columnsMove,
    value: widget.open ? 1 : 0,
  );
  late final _curve = CurvedAnimation(
    parent: _shown,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic.flipped,
  );
  // Whether it lies over the page rather than beside it, and how far it has come to do so.
  bool? _lies;
  late final _over = AnimationController(vsync: this, duration: _columnsMove);
  late final _overIn = CurvedAnimation(
    parent: _over,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeOutCubic.flipped,
  );

  // Heard as it is laid out. Turned while it shows, as a sidebar comes or goes beside it, the page takes its room or gives it back in a
  // column's time.
  void _lie(bool over) {
    if (over == _lies) return;
    final now =
        _lies == null || _shown.value == 0 || Moves.of(context) == Moves.none;
    _lies = over;
    if (now) {
      _over.value = over ? 1 : 0;
    } else {
      over ? _over.forward() : _over.reverse();
    }
  }

  @override
  void didUpdateWidget(GlassInspector old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (Moves.of(context) == Moves.none) {
      _shown.value = widget.open ? 1 : 0;
    } else {
      widget.open ? _shown.forward() : _shown.reverse();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _shown.dispose();
    _overIn.dispose();
    _over.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context),
        rtl = Directionality.of(context) == TextDirection.rtl,
        dark = media.platformBrightness == Brightness.dark,
        desk = macSizesAt(context);
    if (media.size.width < 600) {
      return GlassSheet(
        open: widget.open,
        onOpenChanged: widget.onOpenChanged,
        brightness: widget.brightness,
        semanticLabel: widget.semanticLabel,
        content: (context) => widget.inspector,
        child: widget.child,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        // Beside the page with a Mac's sizes, however narrow that gets: not seen on one.
        _lie(
          !desk &&
              box.maxWidth - media.padding.horizontal - _inspectorWide <
                  _pageLeast,
        );
        return ListenableBuilder(
          listenable: Listenable.merge([_curve, _overIn]),
          builder: (context, _) {
            final t = _curve.value,
                over = _overIn.value * t,
                by = _inspectorWide * (t - over);
            final padding = media.padding.copyWith(
              left: rtl ? media.padding.left + by : media.padding.left,
              right: rtl ? media.padding.right : media.padding.right + by,
            );
            return Stack(
              children: [
                // The page's bar goes on over the inspector, its buttons at the screen's end.
                Positioned.fill(
                  child: MediaQuery(
                    data: media.copyWith(padding: padding),
                    child: SplitBarScope.over(
                      by,
                      under: over > 0
                          ? (wide: _inspectorWide, share: over)
                          : null,
                      // The sidebar's Show Sidebar and a stack's Back are on the page's bar with it too.
                      show: SplitBarScope.showOf(context),
                      showLabel: SplitBarScope.showLabelOf(context),
                      back: SplitBarScope.backOf(context),
                      backLabel: SplitBarScope.backLabelOf(context),
                      desktopRows: SplitBarScope.desktopRowsOf(context),
                      toggle: SplitBarScope.toggleOf(context),
                      child: widget.child,
                    ),
                  ),
                ),
                // The page gets darker with it, and waits; under its glass less, as under a sidebar's.
                if (over > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !widget.open,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () => widget.onOpenChanged?.call(false),
                        child: Stack(
                          children: [
                            for (final (start, end, share) in [
                              (0.0, _inspectorWide * t, dark ? .48 : .2),
                              (null, 0.0, dark ? .48 : .09),
                            ])
                              PositionedDirectional(
                                start: start,
                                end: end,
                                width: start == null
                                    ? _inspectorWide * t
                                    : null,
                                top: 0,
                                bottom: 0,
                                child: ColoredBox(
                                  color: Color.fromRGBO(0, 0, 0, share * over),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (t > 0)
                  PositionedDirectional(
                    end: -_inspectorWide * (1 - t),
                    top: 0,
                    bottom: 0,
                    width: _inspectorWide,
                    child: RawToasterKeepClear(
                      edge: RawKeepClearEdge.end,
                      child: Semantics(
                        label: widget.semanticLabel,
                        container: true,
                        explicitChildNodes: true,
                        child: Shortcuts(
                          shortcuts: const {
                            SingleActivator(LogicalKeyboardKey.escape):
                                DismissIntent(),
                          },
                          child: Actions(
                            actions: {
                              DismissIntent: CallbackAction<DismissIntent>(
                                onInvoke: (_) =>
                                    widget.onOpenChanged?.call(false),
                              ),
                            },
                            child: Stack(
                              children: [
                                PositionedDirectional(
                                  start: 0,
                                  top: -40,
                                  bottom: -40,
                                  end: -40,
                                  child: ColumnGlass(
                                    child: GlassPanel(
                                      thin: 1,
                                      child: Glass(
                                        shape: const GlassShape.rounded(0),
                                        brightness: widget.brightness,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: TonesChange(
                                    brightness: widget.brightness,
                                    builder: (context, dark, strong) =>
                                        _Shade(dark: dark, strong: strong),
                                  ),
                                ),
                                Positioned.fill(
                                  child: MediaQuery(
                                    data: media.copyWith(
                                      padding: media.padding.copyWith(
                                        left: rtl ? media.padding.left : 0,
                                        right: rtl ? 0 : media.padding.right,
                                      ),
                                    ),
                                    child: OnGlass(
                                      child: ColumnGround(
                                        brightness: widget.brightness,
                                        child: BesideGlass(
                                          child: widget.inspector,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Plain parts of the page: the breadcrumb and the pagination. Apple draws neither in glass, so neither has any (a design of our own).

/// A press for words or a glyph lying on the page, as the breadcrumb, the pagination and the banner have them: a faint wash of the ink under
/// a pointer on a desktop, a deeper one while pressed, the keyboard's ring; no glass.
class PlainPress extends StatelessWidget {
  /// Creates it.
  const PlainPress({
    super.key,
    required this.onPressed,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    this.semanticLabel,
    required this.child,
  });

  /// Called on a tap, Enter or Space; off when null.
  final VoidCallback? onPressed;

  /// The corners of the wash and the ring.
  final double radius;

  /// The room round [child].
  final EdgeInsetsGeometry padding;

  /// What a screen reader calls it, in place of its words.
  final String? semanticLabel;

  /// What it shows.
  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: null,
    builder: (context, dark, strong) => RawButton(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, states, child) {
        final on = onPressed != null,
            least = RawTapTargets.of(context).sizeOn();
        final wash = !on
            ? 0.0
            : (states.contains(WidgetState.pressed)
                  ? .12
                  : (hoverShown(context, states) ? .06 : 0.0));
        // Never smaller than the least a tap or a click reaches (a lone "…"): the wash and the ring are what a tap reaches.
        return Ring(
          shown: states.contains(WidgetState.focused),
          shape: GlassShape.rounded(radius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _sideInk.at(dark, strong).withValues(alpha: wash),
              borderRadius: BorderRadius.circular(radius),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least.width,
                minHeight: least.height,
              ),
              child: Padding(
                padding: padding,
                child: Center(widthFactor: 1, heightFactor: 1, child: child),
              ),
            ),
          ),
        );
      },
      child: child,
    ),
  );
}

// Words that can't be chosen, in light and dark, and with more contrast: the tone of the package's other parts when off (a switch's).
const _offWords = Tones(
  Color.fromRGBO(58, 58, 65, .296),
  Color.fromRGBO(235, 235, 245, .291),
  Color.fromRGBO(60, 60, 67, .698),
  Color.fromRGBO(235, 235, 245, .548),
);

/// The tone of words that can't be chosen, for the parts outside this file too.
Color offWordsAt(double dark, double strong) => _offWords.at(dark, strong);

// A breadcrumb's words: 15 points (13 with a Mac's sizes, its chevron as much smaller), the places above in the accent, the one you are in in semibold ink; a chevron 10 high between them, 4
// from each.
const _crumbPad = 6.0,
    _crumbGap = 4.0,
    _crumbChevron = 10.0,
    _crumbWeight = 1.6;

// A Mac's path, as AppKit's path control without pictures: 13 points in the ink at half, 17 between two places with a chevron 6 high in the
// middle; the place held down and its chevron in the ink, at once and at once back.
const _pathPad = 2.0, _pathChevron = 4.8, _pathWeight = 1.2;
const _pathInk = Tones(
  Color(0x80000000),
  Color(0x8EFFFFFF),
  Color(0xB3000000),
  Color(0xB3FFFFFF),
);

/// A path of places, as a page can show where it lies: the places above in the accent, each a button that goes there, and the place you are
/// in last, in the ink; a chevron between them. Where the path is longer than its room, its middle folds into "…", a button that shows the
/// folded places in a menu. No glass: it is the page's own words.
///
/// With a Mac's sizes ([GlassDevice]) it is a Mac's path: every place grey, and the one held down in the ink with the chevron after it.
///
/// ```dart
/// GlassBreadcrumb(
///   items: const ['Photos', '2026', 'Portugal', 'Coast'],
///   onSelected: (i) => setState(() => path.removeRange(i + 1, path.length)),
/// )
/// ```
class GlassBreadcrumb extends StatelessWidget {
  /// Creates a path of [items], the place you are in last.
  const GlassBreadcrumb({
    super.key,
    required this.items,
    this.onSelected,
    this.brightness,
    this.semanticLabel,
  });

  /// The places, from the top to the one you are in.
  final List<String> items;

  /// Called with the place above that a tap or a key chooses; the places can't be chosen when null.
  final ValueChanged<int>? onSelected;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What a screen reader calls the path.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) {
      final ink = pageInk(context).at(dark, strong),
          accent = accentTone(context, dark, strong),
          scaler = MediaQuery.textScalerOf(context),
          desk = macSizesAt(context),
          size = Sizes.of(context).words,
          way = Directionality.of(context);
      final style = DefaultTextStyle.of(context).style
          .merge(TextStyle(fontSize: size, decoration: TextDecoration.none));
      final here = desk ? FontWeight.w400 : FontWeight.w600,
          pad = desk ? _pathPad : _crumbPad,
          grey = _pathInk.at(dark, strong);
      final pick = onSelected,
          n = items.length,
          words = RawWidgetsLocalizations.of(context);
      final chevronHigh = scaler.scale(
            desk ? _pathChevron : _crumbChevron * size / Sizes.touch.words,
          ),
          weight = desk ? _pathWeight : _crumbWeight,
          sepWide = 2 * _crumbGap + chevronHigh * .56 + weight;
      Widget chevron(Color color) => ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _crumbGap),
          child: MenuChevron(
            way: AxisDirection.right,
            color: color,
            height: chevronHigh,
            weight: weight,
          ),
        ),
      );
      // A Mac's place has the chevron after it in its own button.
      final separator = desk
          ? const SizedBox.shrink()
          : chevron(ink.withValues(alpha: .35));
      Widget above(String label, VoidCallback? onPressed, {String? named}) =>
          desk
          ? _PathPlace(
              label: label,
              style: style,
              grey: pick == null ? _offWords.at(dark, strong) : grey,
              ink: ink,
              chevron: chevron,
              semanticLabel: named,
              onPressed: onPressed,
            )
          : PlainPress(
              semanticLabel: named,
              onPressed: onPressed,
              child: SystemLine.own(
                child: Text(
                  label,
                  maxLines: 1,
                  style: style.copyWith(
                    color: pick == null ? _offWords.at(dark, strong) : accent,
                  ),
                ),
              ),
            );
      Widget place(int i) {
        if (i == n - 1) {
          return Flexible(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: pad, vertical: 4),
              child: SystemLine.own(
                child: Text(
                  items[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(
                    fontWeight: here,
                    color: desk ? grey : ink,
                  ),
                ),
              ),
            ),
          );
        }
        return above(items[i], pick == null ? null : () => pick(i));
      }

      return LayoutBuilder(
        builder: (context, room) {
          double wide(String s, FontWeight weight) {
            final p = TextPainter(
              text: TextSpan(
                text: s,
                style: style.merge(TextStyle(fontWeight: weight)),
              ),
              textDirection: way,
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            final w = p.width;
            p.dispose();
            return w + 2 * pad;
          }

          final w = [
            for (var i = 0; i < n; i++)
              wide(items[i], i == n - 1 ? here : FontWeight.w400),
          ];
          // Too long for its room, the path folds the places before the last into "…": it keeps the first place and as many of the last as fit,
          // or, where even the first does not fit beside "…" and the place you are in, only "…" and that place. The place you are in always
          // shows, and is the one cut short if need be.
          var from = 1, first = true;
          if (room.hasBoundedWidth &&
              n > 1 &&
              w.fold(0.0, (a, b) => a + b) + (n - 1) * sepWide >
                  room.maxWidth) {
            final dots = wide('…', FontWeight.w400) + sepWide;
            var used = w.first + sepWide + dots + w.last;
            first = n > 2 && used <= room.maxWidth;
            if (!first) used = dots + w.last;
            from = n - 1;
            while (from - 1 > (first ? 1 : 0) &&
                used + w[from - 1] + sepWide <= room.maxWidth) {
              from--;
              used += w[from] + sepWide;
            }
          }
          final folded = first ? from > 1 : true;
          final row = <Widget>[
            if (n > 0 && first) place(0),
            if (folded) ...[
              if (first) separator,
              GlassContextMenu(
                semanticLabel: words.moreButtonTooltip,
                items: [
                  for (var i = first ? 1 : 0; i < from; i++)
                    GlassMenuItem(
                      label: items[i],
                      onPressed: pick == null ? null : () => pick(i),
                    ),
                ],
                child: Builder(
                  builder: (context) => above(
                    '…',
                    () => GlassContextMenu.showBelow(context),
                    named: words.moreButtonTooltip,
                  ),
                ),
              ),
            ],
          ];
          for (var i = from; i < n; i++) {
            if (row.isNotEmpty) row.add(separator);
            row.add(place(i));
          }
          return Semantics(
            container: true,
            explicitChildNodes: true,
            label: semanticLabel,
            child: Row(mainAxisSize: MainAxisSize.min, children: row),
          );
        },
      );
    },
  );
}

// A place of a Mac's path, with the chevron after it.
class _PathPlace extends StatelessWidget {
  const _PathPlace({
    required this.label,
    required this.style,
    required this.grey,
    required this.ink,
    required this.chevron,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String label;
  final TextStyle style;
  final Color grey, ink;
  final Widget Function(Color color) chevron;
  final String? semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    builder: (context, states, _) {
      final color = states.contains(WidgetState.pressed) ? ink : grey;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: RawTapTargets.of(context).sizeOn().height,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Round the word alone: round the chevron too, the ring would reach the next word.
            Ring(
              shown: states.contains(WidgetState.focused),
              shape: const GlassShape.rounded(5),
              // Between the word and the chevron, touching neither.
              lap: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pathPad),
                child: SystemLine.own(
                  child: Text(
                    label,
                    maxLines: 1,
                    style: style.copyWith(color: color),
                  ),
                ),
              ),
            ),
            chevron(color),
          ],
        ),
      );
    },
  );
}

/// [words] with each run of digits set apart from the words round it (between a first-strong isolate and its end), so that "5 of 12" keeps
/// its order in a line of the other direction.
String isolateNumbers(String words) =>
    words.replaceAllMapped(RegExp(r'\d+'), (m) => '\u{2068}${m[0]}\u{2069}');

/// The direction of [words] by their first letter, as their own language writes them: right to left for Hebrew, Arabic and the scripts
/// written so, else left to right; null without a letter.
TextDirection? wordsDirection(String words) {
  final letter = RegExp(r'\p{L}', unicode: true).firstMatch(words)?[0];
  if (letter == null) return null;
  final c = letter.runes.first;
  final rtl =
      (c >= 0x0590 && c <= 0x08FF) ||
      (c >= 0xFB1D && c <= 0xFDFF) ||
      (c >= 0xFE70 && c <= 0xFEFF) ||
      (c >= 0x10800 && c <= 0x10FFF) ||
      (c >= 0x1E800 && c <= 0x1EFFF);
  return rtl ? TextDirection.rtl : TextDirection.ltr;
}

// Where the places on the glass stop making room for larger words: as a bar's do.
const _pagesMost = 1.5;

/// Pages, as a long list or a search on a wide page is split, between a step back and a step on, round glass buttons.
///
/// With an iPad's or a Mac's sizes the pages are places on a capsule of glass. The page shown is its mark, which rises into a clear drop
/// where you touch and goes along as you pull, as a segmented control's. The capsule holds as many places at every page (with the default
/// [window]), each as wide as the widest number, so that it keeps its width and the numbers turn over in it.
/// "…" stands for pages folded away; a touch on it steps a few pages that way. Where the steps don't fit beside the places, the places stand
/// alone. On a phone, and where the places don't fit, "3 of 20" stands between the steps instead, on glass that opens a menu of every page,
/// so it needs an [Overlay] above it, as a `GlassApp` has. The keys take the places as one stop: the arrows go a page back or on, Home and End
/// to the first and the last.
///
/// Pages count from 0 and show from 1. A screen reader hears each place as "3 of 12", "…" as the page it goes to and the one shown as
/// selected, the steps as Previous and Next page, and the row as a navigation region named [semanticLabel].
///
/// ```dart
/// GlassPagination(index: page, count: 12, onChanged: (p) => setState(() => page = p))
/// ```
class GlassPagination extends StatelessWidget {
  /// Creates a row for [index] of [count].
  const GlassPagination({
    super.key,
    required this.index,
    required this.count,
    required this.onChanged,
    this.window = const RawPageWindow(),
    this.brightness,
    this.semanticLabel,
  }) : assert(count >= 0, 'count is not negative'),
       assert(
         count == 0 || (index >= 0 && index < count),
         'index is one of the pages',
       );

  /// The page shown, counted from 0: the first is 0, though its place says 1.
  final int index;

  /// How many pages there are.
  final int count;

  /// Called with the page a place, the menu or a step goes to; off when null.
  final ValueChanged<int>? onChanged;

  /// Which pages have places around the one shown, and where "…" folds the rest.
  final RawPageWindow window;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  // The page [place] goes to: its own, or for "…" a run of pages that way, as far as the pages it folds away reach.
  int _goes(RawPageItem place) {
    if (!place.isGap) return place.first;
    final run = 2 * window.siblings + 1;
    return (place.first > index ? index + run : index - run).clamp(
      place.first,
      place.last,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: _pagesMost,
        child: Builder(
          builder: (context) => Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.navigation,
            label: semanticLabel,
            child: _row(context, dark, strong),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, double dark, double strong) {
    final sizes = Sizes.of(context),
        words = RawWidgetsLocalizations.of(context),
        scaler = MediaQuery.textScalerOf(context),
        way = Directionality.of(context),
        on = onChanged != null,
        style = DefaultTextStyle.of(context).style.merge(
          TextStyle(
            fontSize: sizes.body,
            height: 1.2,
            leadingDistribution: TextLeadingDistribution.even,
            decoration: TextDecoration.none,
            color: on ? _sideInk.at(dark, strong) : _offWords.at(dark, strong),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
    // As high as a round button, and higher by what larger words take.
    final high = sizes.key + 1.2 * (scaler.scale(sizes.body) - sizes.body);
    Widget step(bool next) {
      final to = next ? index + 1 : index - 1;
      // As high as the row, and not higher, as a round button with larger words would be; its chevron grows with them.
      return MediaQuery.withNoTextScaling(
        child: GlassButton.round(
          diameter: high,
          onPressed: on && to >= 0 && to < count ? () => onChanged!(to) : null,
          brightness: brightness,
          semanticLabel: next
              ? words.nextPageTooltip
              : words.previousPageTooltip,
          icon: _PageStep(next: next, grown: high / sizes.key),
        ),
      );
    }

    Widget row(Widget middle) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [step(false), middle, step(true)],
    );
    final places = window.itemsFor(index, count);
    final digits = TextPainter(
      text: TextSpan(
        text: words.formatDecimal(count),
        style: style.copyWith(fontWeight: FontWeight.w600),
      ),
      textDirection: way,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final place = math.max(high - 6, digits.width + 16);
    digits.dispose();
    final phone =
        !macSizesAt(context) && MediaQuery.sizeOf(context).shortestSide < 600;
    return LayoutBuilder(
      builder: (context, room) {
        final glass = places.length * place + 8, steps = 2 * (high + 8);
        bool fits(double need) =>
            !room.hasBoundedWidth || need <= room.maxWidth;
        if (phone || !fits(glass)) {
          return row(Flexible(child: _count(context, words, style, high)));
        }
        final pages = _places(words, places, style, place, high);
        // Too narrow for the steps too: the places alone, the next page beside the one shown.
        return fits(glass + steps) ? row(pages) : pages;
      },
    );
  }

  // The pages on a capsule of glass, the page shown its mark. A screen reader finds a button over each place; the keys take them as one.
  Widget _places(
    RawWidgetsLocalizations words,
    List<RawPageItem> places,
    TextStyle style,
    double place,
    double high,
  ) {
    final chosen = places.indexWhere((p) => !p.isGap && p.first == index),
        on = onChanged != null;
    void go(int to) {
      if (to != index) onChanged!(to);
    }

    return _PagesKeys(
      index: index,
      count: count,
      onChanged: onChanged,
      child: Glass(
        brightness: brightness,
        child: WholeGlass(
          edge: 4,
          child: SizedBox(
            width: places.length * place,
            height: high - 8,
            child: Stack(
              children: [
                ExcludeSemantics(
                  child: ExcludeFocus(
                    child: GlassChoice.segments(
                      count: places.length,
                      chosen: math.max(chosen, 0),
                      atOnce: true,
                      brightness: brightness,
                      onChosen: on ? (i) => go(_goes(places[i])) : null,
                      itemBuilder: (context, i, here) => Center(
                        child: Text(
                          places[i].isGap
                              ? '…'
                              : words.formatDecimal(places[i].first + 1),
                          maxLines: 1,
                          style: style.copyWith(
                            fontWeight: here
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Empty, so that a pointer goes on to the places under it.
                Positioned.fill(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, p) in places.indexed)
                        SizedBox(
                          width: place,
                          child: Semantics(
                            container: true,
                            button: true,
                            selected: i == chosen,
                            enabled: on,
                            label: words.positionLabel(_goes(p) + 1, count),
                            onTap: on ? () => go(_goes(p)) : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // "3 of 20" on glass, which opens a menu of every page.
  Widget _count(
    BuildContext context,
    RawWidgetsLocalizations words,
    TextStyle style,
    double high,
  ) {
    final label = words.positionLabel(index + 1, count);
    final face = SizedBox(
      height: high,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          widthFactor: 1,
          child: Text(
            isolateNumbers(label),
            textDirection: wordsDirection(label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
    if (onChanged == null || count < 2) {
      return Glass(
        brightness: brightness,
        child: Semantics(label: label, excludeSemantics: true, child: face),
      );
    }
    return GlassMenu(
      brightness: brightness,
      semanticLabel: label,
      fixedOrder: true,
      items: [
        for (var p = 0; p < count; p++)
          GlassMenuItem(
            label: words.formatDecimal(p + 1),
            checked: p == index,
            onPressed: () {
              if (p != index) onChanged!(p);
            },
          ),
      ],
      child: face,
    );
  }
}

// The places take the keys as one, a ring round their glass: the arrows go a page back or on, Home and End to the first and the last.
class _PagesKeys extends StatefulWidget {
  const _PagesKeys({
    required this.index,
    required this.count,
    required this.onChanged,
    required this.child,
  });

  final int index;
  final int count;
  final ValueChanged<int>? onChanged;
  final Widget child;

  @override
  State<_PagesKeys> createState() => _PagesKeysState();
}

class _PagesKeysState extends State<_PagesKeys> {
  var _shown = false;
  late final _focus = RawFocusShown((shown) {
    if (mounted) setState(() => _shown = shown);
  });

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final change = widget.onChanged;
    if (change == null || event is KeyUpEvent) return KeyEventResult.ignored;
    final back = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => widget.index + back,
      LogicalKeyboardKey.arrowRight => widget.index - back,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => widget.count - 1,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    final page = to.clamp(0, widget.count - 1);
    if (page != widget.index) change(page);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: widget.onChanged != null,
    skipTraversal: widget.onChanged == null,
    includeSemantics: false,
    onFocusChange: _focus.onFocusChange,
    onKeyEvent: _key,
    child: Ring(
      shown: _shown,
      shape: const GlassShape.capsule(),
      child: widget.child,
    ),
  );
}

// A step's chevron, in its button's ink, pointing the way it goes along the line.
class _PageStep extends StatelessWidget {
  const _PageStep({required this.next, required this.grown});

  final bool next;

  // How much larger than at the reader's usual text size.
  final double grown;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return MenuChevron(
      way: next ? AxisDirection.right : AxisDirection.left,
      color: icon.color ?? const Color(0xFF000000),
      height: (icon.size ?? 20) * .75 * grown,
      weight: 2,
    );
  }
}
