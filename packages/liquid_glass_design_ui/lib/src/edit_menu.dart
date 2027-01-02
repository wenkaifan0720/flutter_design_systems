import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/gestures.dart' show GestureBinding, kTouchSlop;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawTextSelectionMenu,
        RawTextSelectionMenuBar,
        RawWidgetsLocalizations;

import 'change.dart';
import 'desk_menu.dart' show DeskAnchor, DeskMenu;
import 'float.dart'
    show MenuChevron, MenuLine, MenuRow, menuPad, menuRed, menuWidth;
import 'built_in_words.dart';
import 'glass.dart';
import 'group.dart';
import 'hover.dart' show hoverShown, presentsAsPhone;
import 'laws.dart';
import 'menu_item.dart' show GlassMenuItem;
import 'motion.dart';
import 'press_reach.dart';
import 'rows.dart';
import 'run.dart';
import 'sizes.dart' show GlassDevice, GlassDeviceScope;
import 'tone.dart' show ColourOnGlass;
import 'tones.dart';
import 'squircle.dart';
import 'soft.dart';

/// One entry of a [GlassEditMenu]: one of Flutter's ([GlassEditMenuItem.button]), one of the app's, or a submenu of more of them.
///
/// ```dart
/// GlassEditMenu(
///   anchors: editableTextState.contextMenuAnchors,
///   items: [
///     for (final item in editableTextState.contextMenuButtonItems) GlassEditMenuItem.button(item),
///     GlassEditMenuItem(label: 'Look Up', icon: const Icon(Symbols.search), onPressed: () => lookUp(controller.text)),
///     GlassEditMenuItem.submenu(label: 'Format', items: [GlassEditMenuItem(label: 'Bold', onPressed: bold)]),
///   ],
/// )
/// ```
@immutable
class GlassEditMenuItem {
  /// An entry named [label], with [icon] before it in the open menu, that runs [onPressed]. It is grey and does nothing when that is null.
  const GlassEditMenuItem({
    required String this.label,
    this.icon,
    required this.onPressed,
    this.isDestructiveAction = false,
  }) : button = null,
       items = null,
       _selects = false;

  // What iOS offers at a caret in some text and Flutter doesn't: the word there. It names itself, and a desktop's menu goes without it.
  const GlassEditMenuItem._select(VoidCallback this.onPressed)
    : button = null,
      label = null,
      icon = null,
      items = null,
      isDestructiveAction = false,
      _selects = true;

  // Measured on Apple's.
  /// An entry named [label] that opens [items]. Chosen in the capsule, the menu opens with only them, under [label] in small grey
  /// letters; chosen in the open menu, they lie over it under a heading of [label], and the heading or a tap on the menu puts them away
  /// (as Replace... and AutoFill do on iOS).
  const GlassEditMenuItem.submenu({
    required String this.label,
    this.icon,
    required List<GlassEditMenuItem> this.items,
  }) : button = null,
       onPressed = null,
       isDestructiveAction = false,
       _selects = false;

  /// One of Flutter's, in the app's language when it has no label of its own. Cut, Copy and Paste make the row of marks at the top of the
  /// open menu; Look Up and Search Web are a group there, and Share another. Flutter's have marks of their own, but for [icon].
  const GlassEditMenuItem.button(ContextMenuButtonItem this.button, {this.icon})
    : label = null,
      onPressed = null,
      isDestructiveAction = false,
      items = null,
      _selects = false;

  final bool _selects;

  /// The Flutter entry it stands for, if any.
  final ContextMenuButtonItem? button;

  /// What it says; null for [button]'s.
  final String? label;

  /// Its mark in the open menu, in the row's colour and size. Left out at the largest text sizes, as Apple does, and in a Mac's menu, which
  /// has words alone from macOS 27 on.
  final Widget? icon;

  /// What choosing it does.
  final VoidCallback? onPressed;

  /// Whether it destroys something: it is red.
  final bool isDestructiveAction;

  /// What a submenu holds.
  final List<GlassEditMenuItem>? items;
}

// The motion.
/// The menu iOS shows at selected text, on glass: a capsule of what can be done with it (Cut, Copy, Paste...) under the selection, or
/// over it where the keyboard leaves no room, with as many as fit in a phone's width or, on a wider screen, in 500 points. Its chevron opens all of them as a menu, Cut, Copy
/// and Paste in a row of marks at its top. For a field's `contextMenuBuilder`.
///
/// With a Mac's sizes ([GlassDevice]) the menu that a right-click or the keys ask for is a Mac's, at the pointer, as the package's other
/// menus are there. Its rows are AppKit's for the same text: Look Up, Search Web, Cut Copy Paste and Share, each a group of its own; Cut,
/// Copy and Paste there whether or not they can do anything, grey where they can't; Copy alone over words that can only be selected; Cut,
/// Copy, Paste, Delete and Select All in a field of hidden words. The arrows, Return and Escape go through it, and the field keeps its focus
/// and its selection. A finger keeps the capsule. On an iPad a mouse opens the whole menu at once at the pointer, as iPadOS makes its edit
/// menu a context menu for a secondary click; on an iPhone, which has no pointer, a mouse is a finger.
///
/// ```dart
/// RawTextField(
///   controller: controller,
///   contextMenuBuilder: (context, editableTextState) => GlassEditMenu.editableText(editableTextState: editableTextState),
///   builder: (context, field) => field.editableText,
/// )
/// ```
///
/// The menu keeps the order of [items]. Look Up and Search Web make a group in the open menu, Share another, as on iOS; an entry of the
/// app's stays with the group before it. An entry with [GlassEditMenuItem.items] opens them, as Replace... does on iOS.
///
/// The capsule comes out of nothing in about a sixth of a second; the chevron's capsule draws in towards it, a drop falls out of its end
/// and swells into the menu, and when the menu goes, its glass shrinks into the selection. Under a finger the capsule grows and
/// lights up as glass does.
class GlassEditMenu extends StatefulWidget {
  /// The menu of [items] at [anchors].
  const GlassEditMenu({
    super.key,
    required this.anchors,
    required this.items,
    this.brightness,
  }) : _field = null,
       _region = null;

  /// The menu of Flutter's [buttonItems] at [anchors].
  GlassEditMenu.buttonItems({
    super.key,
    required this.anchors,
    required List<ContextMenuButtonItem> buttonItems,
    this.brightness,
  }) : items = [for (final b in buttonItems) GlassEditMenuItem.button(b)],
       _field = null,
       _region = null;

  /// The menu of what [editableTextState] can do with its selection, at the selection. At a caret in some text it offers to select the word
  /// there too, as iOS's does.
  GlassEditMenu.editableText({
    super.key,
    required EditableTextState editableTextState,
    this.brightness,
  }) : anchors = editableTextState.contextMenuAnchors,
       items = _itemsOf(editableTextState),
       _field = editableTextState,
       _region = null;

  static List<GlassEditMenuItem> _itemsOf(EditableTextState field) => [
    for (final b in field.contextMenuButtonItems) ...[
      if (b.type == ContextMenuButtonType.selectAll && _wordAt(field) != null)
        GlassEditMenuItem._select(_Selects.of(field).word),
      GlassEditMenuItem.button(b),
    ],
  ];

  // The word at the caret of [field]: the one it stands in or at the end of, else the next one, else the last. Null where some text is
  // selected already, and where there is none or it is hidden.
  static TextSelection? _wordAt(EditableTextState field) {
    final text = field.textEditingValue.text,
        at = field.textEditingValue.selection;
    if (field.widget.obscureText || !at.isValid || !at.isCollapsed) return null;
    bool inWord(int i) =>
        i >= 0 && i < text.length && text[i].trim().isNotEmpty;
    var i = at.baseOffset;
    if (!inWord(i) && inWord(i - 1)) i--;
    while (i < text.length && !inWord(i)) {
      i++;
    }
    while (i >= 0 && !inWord(i)) {
      i--;
    }
    if (i < 0) return null;
    final word = field.renderEditable.getWordBoundary(TextPosition(offset: i));
    return word.isCollapsed
        ? null
        : TextSelection(baseOffset: word.start, extentOffset: word.end);
  }

  /// The menu of what [selectableRegionState] can do with its selection, for the `contextMenuBuilder` of a `SelectionArea` or a
  /// [SelectableRegion]. A [SelectableRegion] asks for a menu only if its `selectionControls` mix in [TextSelectionHandleControls], which
  /// [emptyTextSelectionControls] do not.
  GlassEditMenu.selectableRegion({
    super.key,
    required SelectableRegionState selectableRegionState,
    this.brightness,
  }) : anchors = selectableRegionState.contextMenuAnchors,
       items = [
         for (final b in selectableRegionState.contextMenuButtonItems)
           GlassEditMenuItem.button(b),
       ],
       _field = null,
       _region = selectableRegionState;

  /// The same with more [items] than Flutter's.
  @internal
  const GlassEditMenu.region({
    super.key,
    required SelectableRegionState region,
    required this.anchors,
    required this.items,
    this.brightness,
  }) : _field = null,
       _region = region;

  /// Where the selection is, on the screen.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers, in order. With none, it shows nothing.
  final List<GlassEditMenuItem> items;

  /// Light or dark glass; null: the platform's.
  final Brightness? brightness;

  // The field or the words it is for, where the constructor is told: a Mac's menu takes its rows from what they are.
  final EditableTextState? _field;
  final SelectableRegionState? _region;

  @override
  State<GlassEditMenu> createState() => _GlassEditMenuState();
}

// Select and Select All for a field. One for each field, so that the system's menu, built again, is the same.
class _Selects {
  _Selects(this.field);

  factory _Selects.of(EditableTextState field) =>
      _all[field] ??= _Selects(field);

  static final _all = Expando<_Selects>();

  final EditableTextState field;

  // The word at the caret as it is chosen.
  void word() {
    if (!field.mounted) return;
    if (GlassEditMenu._wordAt(field) case final word?) {
      field.userUpdateTextEditingValue(
        field.textEditingValue.copyWith(selection: word),
        SelectionChangedCause.toolbar,
      );
    }
  }

  // From the system's menu, which goes with every choice: iOS's fields then show what can be done with what is selected.
  void systemWord() {
    word();
    _menuAgain();
  }

  void systemAll() {
    if (!field.mounted) return;
    field.selectAll(SelectionChangedCause.toolbar);
    _menuAgain();
  }

  void _menuAgain([int frames = 60]) {
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      // False while the last one is still there.
      if (field.mounted && !field.showToolbar() && frames > 0) {
        _menuAgain(frames - 1);
      }
    });
  }
}

/// What iOS's own menu shows for [field], in its words, with Select at a caret, which iOS's fields have and Flutter's don't. Select All is
/// ours too: after iOS's the field shows neither the selection's knobs nor the menu again.
List<IOSSystemContextMenuItem> systemEditItems(
  BuildContext context,
  EditableTextState field,
) => [
  for (final item in RawTextSelectionMenu.systemItems(context, field)) ...[
    if (item is IOSSystemContextMenuItemSelectAll) ...[
      if (GlassEditMenu._wordAt(field) != null)
        IOSSystemContextMenuItemCustom(
          title: BuiltInWords.of(context).select,
          onPressed: _Selects.of(field).systemWord,
        ),
      IOSSystemContextMenuItemCustom(
        title: RawWidgetsLocalizations.of(context).selectAllButtonLabel,
        onPressed: _Selects.of(field).systemAll,
      ),
    ] else
      item,
  ],
];

// One entry as the menu shows it.
class _Item {
  _Item(this.of, this.label, this.type, this.onPressed, this.icon);

  factory _Item.of(BuildContext context, GlassEditMenuItem item) {
    final b = item.button;
    if (b == null) {
      return _Item(
        item,
        item._selects ? BuiltInWords.of(context).select : item.label!,
        ContextMenuButtonType.custom,
        item.onPressed,
        item._selects ? const _Mark(_Glyph.word) : item.icon,
      );
    }
    final glyph = _Glyph.of(b.type);
    return _Item(
      item,
      RawTextSelectionMenu.labelOf(context, b),
      b.type,
      b.onPressed,
      item.icon ?? (glyph == null ? null : _Mark(glyph)),
    );
  }

  final GlassEditMenuItem of;
  final String label;
  final ContextMenuButtonType type;
  final VoidCallback? onPressed;
  final Widget? icon;

  List<GlassEditMenuItem>? get items => of.items;
  bool get cell =>
      type == ContextMenuButtonType.cut ||
      type == ContextMenuButtonType.copy ||
      type == ContextMenuButtonType.paste;
}

// Whether a finger or a pen asked for the menu. A right-click's anchors are one point, where it pressed; a selection's are two, its top and
// its foot, and then Flutter's highlight mode tells a finger or a pen (touch, after one of them) from the keys (traditional, after a key).
bool _byFinger(TextSelectionToolbarAnchors anchors) =>
    anchors.secondaryAnchor != null &&
    FocusManager.instance.highlightMode == FocusHighlightMode.touch;

// A Mac's groups of rows, in their order: Look Up, Search Web, the edits, Share, and what else Flutter offers (Scan Text).
const _editGroup = 2, _otherGroup = 4;
int? _deskGroupOf(ContextMenuButtonType type) => switch (type) {
  ContextMenuButtonType.lookUp => 0,
  ContextMenuButtonType.searchWeb => 1,
  ContextMenuButtonType.cut ||
  ContextMenuButtonType.copy ||
  ContextMenuButtonType.paste ||
  ContextMenuButtonType.delete ||
  ContextMenuButtonType.selectAll => _editGroup,
  ContextMenuButtonType.share => 3,
  ContextMenuButtonType.liveTextInput => _otherGroup,
  ContextMenuButtonType.custom => null,
};

// The capsule coming (from the double tap's lift: nothing for 50 ms, then .67 of its width 25 ms later, .87 at 58, .95 at 93, all there
// by 140 and a hair past), and, with less motion, only fading in, as late.
const _comeWait = .045;
final _arrive = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 1200,
      ratio: .85,
    ),
    _calm = SpringDescription.withDampingRatio(mass: 1, stiffness: 600);

// From the selection's line to the capsule, clear of its handles (the line ends at 311, the capsule starts at 326).
const _off = 15.0;

// The ink of the lines between the capsule's entries, and of the circle around its chevron, on light glass and on dark; with more
// contrast the circle is darker on light glass and lighter on dark (230 on 254, 64 on 46), and lighter on dark glass that lets less
// through (38 on 20).
const _seam = Tones(
      Color(0x17000000),
      Color(0x21000000),
      Color(0x17000000),
      Color(0x21000000),
    ),
    _well = Tones(
      Color(0x0B000000),
      Color(0x11000000),
      Color(0x18000000),
      Color(0x16FFFFFF),
    ),
    _denseWell = Tones(
      Color(0x0B000000),
      Color(0x14FFFFFF),
      Color(0x18000000),
      Color(0x16FFFFFF),
    );

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);

// A submenu's name over its rows when it opens from the capsule: 13 points, grey ("Replace..." 140..198, its capitals 9 high).
const _title = Tones(
  Color(0x73000000),
  Color(0x99FFFFFF),
  Color(0x99000000),
  Color(0xCCFFFFFF),
);

// Under a submenu the open menu draws back, 4 points on each side, and lies 33 lower (Replace... and AutoFill alike).
const _down = 33.0, _up = 4.8;

// How wide the capsule is at most, as on an iPad (iPadOS 27.2, upright and on its side: 13 entries of 35.5 stand on it, 497.5 wide, and a
// fourteenth is behind the chevron).
const _widest = 500.0;

// The way out of the capsule, in seconds from the chevron (fitted frame by frame): the capsule draws in towards its end, as the square of the time over 82 ms (74 points in at 44
// ms, 132 at 60), and is gone after 72; a drop falls out of its end 40 ms in, 40 wide and 30 high, 18 in from that end under it, and each of its sides goes to the menu's on a
// spring of its own (the end's settles at once, the far side and the top swing 7 and 6 points past). The words come between 80 and 170 ms, sharpening until 190.
const _collapse = .082, _gone = .072, _born = .04, _late = .7;
final _sideNear = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 911,
      ratio: .99,
    ),
    _sideFar = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 422,
      ratio: .74,
    ),
    // The top a little stiffer than first fitted: Apple's top is at 226 by 204 ms, 203 at its highest by 310 and 208 by 440.
    _top = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 250,
      ratio: .74,
    ),
    _foot = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 709,
      ratio: .75,
    );

double _step(SpringDescription s, double t) =>
    t <= 0 ? 0 : SpringSimulation(s, 0, 1, 0).x(t);

class _GlassEditMenuState extends State<GlassEditMenu>
    with TickerProviderStateMixin {
  late final _come = AnimationController.unbounded(vsync: this);
  // Seconds since the menu began to open out of the capsule; it runs once.
  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_late * 1000).round()),
  );
  final _rows = OpenedRows(), _seen = _Seen();
  var _open = false, _armed = false, _came = false;
  GlassEditMenuItem? _alone, _sub;
  double _subTop = 0;
  final _keys = <GlassEditMenuItem, GlobalKey>{};
  final _menuKey = GlobalKey(debugLabel: 'GlassEditMenu menu');
  OverlayState? _overlay;
  var _moves = Moves.all;
  ({double dark, double strong}) _tones = (dark: 0, strong: 0);
  // A field loses its focus, and so its menu, as a finger comes down outside it; on an iPhone the menu goes as that finger is lifted.
  final _fingers = _Fingers();
  // Which menu it is, settled as it comes: a Mac's (a pointer or the keys asked for it where the parts have a Mac's sizes), the whole menu
  // at once at the pointer (a pointer on an iPad), or the capsule (a finger, and a mouse on an iPhone).
  bool? _desk;
  bool _list = false;
  // That of the part its field is in.
  late final GlassDevice _device;
  // What the glass showed last, for its ghost to carry away.
  Widget? _words;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _overlay = Overlay.maybeOf(context);
    _moves = Moves.of(context);
    if (_desk == null) {
      // Flutter lays the menu in the outermost overlay and hands nothing on of what is round the field.
      final State? of = widget._field ?? widget._region;
      _device = GlassDevice.of(of != null && of.mounted ? of.context : context);
      final pointer = !_byFinger(widget.anchors);
      _desk = pointer && _device == GlassDevice.desktop;
      _list = pointer && !_desk! && !presentsAsPhone(context);
    }
    if (_desk!) return;
    if (_came) return;
    _came = true;
    FocusManager.instance.addEarlyKeyEventHandler(_escape);
    if (_moves == Moves.none) {
      _come.value = 1;
    } else {
      _come.animateWith(
        _Late(
          _comeWait,
          SpringSimulation(_moves == Moves.calm ? _calm : _arrive, 0, 1, 0),
        ),
      );
    }
  }

  // Escape closes the menu alone, before anything round the field hears of it: it took the words out of a search with it.
  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _hide();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    if (!_ghost()) _fingers.dispose();
    _come.dispose();
    _clock.dispose();
    super.dispose();
  }

  // The glass shrinks into the selection after the menu has gone: in the overlay, once this frame is done. Whether there is one.
  bool _ghost() {
    final overlay = _overlay, rect = _seen.shown, at = _seen.origin;
    if (overlay == null ||
        rect == null ||
        at == null ||
        _moves == Moves.none ||
        !overlay.mounted) {
      return false;
    }
    final a = widget.anchors,
        to =
            Offset(
              a.primaryAnchor.dx,
              (a.primaryAnchor.dy + (a.secondaryAnchor ?? a.primaryAnchor).dy) /
                  2,
            ) +
            at;
    final ghost = _Ghost(
      rect: rect.shift(at),
      round: _open ? 34 : null,
      to: to,
      brightness: widget.brightness,
      calm: _moves == Moves.calm,
      fingers: _fingers..menuGoes(),
      words: _words,
    );
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!overlay.mounted) return ghost.fingers.dispose();
        late final OverlayEntry entry;
        entry = OverlayEntry(
          builder: (context) =>
              _GhostView(ghost: ghost, done: () => entry.remove()),
        );
        overlay.insert(entry);
      })
      ..ensureVisualUpdate();
    return true;
  }

  void _expand({GlassEditMenuItem? alone}) {
    if (_open) return;
    setState(() {
      _open = true;
      _alone = alone;
      _armed = _moves == Moves.all;
    });
    if (_moves == Moves.all) {
      // Laid out once where it will be, unseen; the drop sets off in the next frame.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _armed = false);
        _clock.forward(from: 0);
      });
    } else {
      _clock.value = 0;
      _clock.animateTo(
        1,
        duration: _moves == Moves.none
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _openSub(GlassEditMenuItem item) {
    final row = _keys[item]?.currentContext?.findRenderObject(),
        menu = _menuKey.currentContext?.findRenderObject();
    if (row is! RenderBox || menu is! RenderBox) return;
    // Where the row will be once the menu has drawn back about its middle.
    final w = menu.size.width,
        h = menu.size.height,
        k = (w - 8) / w,
        top = row.localToGlobal(Offset.zero, ancestor: menu).dy;
    setState(() {
      _sub = item;
      _subTop = h / 2 + k * (top - h / 2);
    });
  }

  void _shut() => setState(() => _sub = null);

  // A Mac's menu at the pointer, or under the selection where the keys asked for it.
  Widget _deskMenu(BuildContext context) {
    final rows = _deskRows(context);
    if (rows.isEmpty) return const SizedBox.shrink();
    final a = widget.anchors;
    return DeskMenu(
      items: rows,
      anchor: DeskAnchor.point(a.secondaryAnchor ?? a.primaryAnchor),
      onClose: _hide,
      brightness: widget.brightness,
      keys: a.secondaryAnchor != null,
      takesFocus: false,
    );
  }

  void _hide() {
    if (widget._field case final field?) {
      field.hideToolbar(false);
    } else if (widget._region case final region?) {
      region.hideToolbar(false);
    } else {
      ContextMenuController.removeAny();
    }
  }

  // The rows as AppKit gives them for the same text (macOS 27.3: an NSTextField's, an NSTextView's, a selectable label's and an
  // NSSecureTextField's): Look Up, Search Web, Cut Copy Paste and Share in groups of their own, in that order; Cut, Copy and Paste whether
  // or not they can do anything, grey where they can't; Copy alone over words that can only be selected; Cut, Copy, Paste, Delete and
  // Select All in a field of hidden words; Select All nowhere else. An entry of the app's stays with the group before it. None has a mark:
  // from macOS 27 on AppKit hides a menu's images.
  List<GlassMenuItem> _deskRows(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context), field = widget._field;
    final groups = [for (var g = 0; g <= _otherGroup; g++) <GlassMenuItem>[]];
    final edits = <ContextMenuButtonType, GlassMenuItem>{},
        afterEdits = <GlassMenuItem>[];
    GlassMenuItem row(_Item e) => switch (e.items) {
      final items? => GlassMenuItem.submenu(
        label: e.label,
        items: [for (final c in items) row(_Item.of(context, c))],
      ),
      null => GlassMenuItem(
        label: e.label,
        onPressed: e.onPressed,
        isDestructiveAction: e.of.isDestructiveAction,
      ),
    };
    var group = _editGroup;
    for (final item in widget.items) {
      // AppKit has no Select.
      if (item._selects) continue;
      final e = _Item.of(context, item), g = _deskGroupOf(e.type);
      if (g == null) {
        (group == _editGroup ? afterEdits : groups[group]).add(row(e));
        continue;
      }
      group = g;
      if (g == _editGroup) {
        edits[e.type] = row(e);
      } else {
        groups[g].add(row(e));
      }
    }
    GlassMenuItem edit(
      ContextMenuButtonType type,
      String label, [
      VoidCallback? act,
    ]) => edits[type] ?? GlassMenuItem(label: label, onPressed: act);
    final cut = edit(ContextMenuButtonType.cut, words.cutButtonLabel),
        copy = edit(ContextMenuButtonType.copy, words.copyButtonLabel),
        paste = edit(ContextMenuButtonType.paste, words.pasteButtonLabel);
    final has = edits.containsKey;
    if (field != null && field.widget.obscureText) {
      final value = field.textEditingValue, s = value.selection;
      groups[_editGroup] = [
        cut,
        copy,
        paste,
        edit(
          ContextMenuButtonType.delete,
          words.deleteButtonTooltip,
          field.widget.readOnly || !s.isValid || s.isCollapsed
              ? null
              : () => field.userUpdateTextEditingValue(
                  value.replaced(s, ''),
                  SelectionChangedCause.toolbar,
                ),
        ),
        edit(
          ContextMenuButtonType.selectAll,
          words.selectAllButtonLabel,
          value.text.isEmpty
              ? null
              : () => field.selectAll(SelectionChangedCause.toolbar),
        ),
        ...afterEdits,
      ];
    } else {
      groups[_editGroup] = [
        if (field != null ||
            has(ContextMenuButtonType.cut) ||
            has(ContextMenuButtonType.paste)) ...[
          cut,
          copy,
          paste,
        ] else if (widget._region != null || has(ContextMenuButtonType.copy))
          copy,
        if (edits[ContextMenuButtonType.delete] case final delete?) delete,
        ...afterEdits,
      ];
    }
    final rows = <GlassMenuItem>[];
    for (final g in groups) {
      if (g.isEmpty) continue;
      if (rows.isNotEmpty) rows.add(const GlassMenuItem.divider());
      rows.addAll(g);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => GlassDeviceScope(
    device: _device,
    child: Builder(builder: _desk! ? _deskMenu : _fingerMenu),
  );

  Widget _fingerMenu(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final items = [for (final i in widget.items) _Item.of(context, i)];
    final list = _list;
    final media = MediaQuery.of(context),
        scaler = media.textScaler,
        rtl = Directionality.of(context) == TextDirection.rtl;
    // Kept for what runs outside a build as well: a change of Reduce Motion alone comes as a build, not as a change of dependencies.
    final margin = scaler.scale(20),
        pad = media.padding,
        big = scaler.scale(17) >= 28,
        moves = _moves = Moves.of(context);
    final bounds = Rect.fromLTRB(
      pad.left + margin,
      pad.top + 8,
      media.size.width - pad.right - margin,
      media.size.height - math.max(pad.bottom, media.viewInsets.bottom) - 8,
    );
    final dense = GlassScope.reduceTransparencyOf(context);
    final width = big ? bounds.width : menuWidth;
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        _tones = (dark: dark, strong: strong);
        final ink = _ink.at(dark, strong);
        return _Origin(
          seen: _seen,
          child: AnimatedBuilder(
            animation: Listenable.merge([_come, _clock]),
            builder: (context, _) {
              final come = _come.value,
                  open = list ? 1.0 : (_open ? _clock.value : 0.0);
              // Seconds since the drop set off, while it moves; null at rest.
              final double? tau =
                  !list &&
                      _open &&
                      moves == Moves.all &&
                      !_armed &&
                      _clock.isAnimating
                  ? _clock.value * _late
                  : null;
              final flows = tau != null;
              final capsule =
                  !list &&
                  (!_open ||
                      _armed ||
                      (flows && tau < _gone) ||
                      (!flows && moves != Moves.all && open < 1));
              final drop = list || _open;
              final menuShown = list || (_open && !_armed);
              final menu = _menu(
                items,
                ink: ink,
                width: width,
                big: big,
                faded: _sub != null,
              );
              if (_open && !flows) _words = menu;
              final stage = CustomMultiChildLayout(
                delegate: _Stand(
                  anchors: widget.anchors,
                  bounds: bounds,
                  rtl: rtl,
                  list: list,
                  seen: _seen,
                  tau: tau,
                  subTop: _subTop,
                ),
                children: [
                  if (capsule)
                    LayoutId(
                      id: _Part.bar,
                      child: IgnorePointer(
                        ignoring: _open,
                        child: ExcludeSemantics(
                          excluding: _open,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: scaler.scale(_widest),
                            ),
                            child: _capsule(
                              items,
                              ink: ink,
                              dark: dark,
                              strong: strong,
                              dense: dense,
                              moves: moves,
                              come: come,
                              fade: flows
                                  ? (1 - tau / .035).clamp(0.0, 1.0)
                                  : (_open ? 1 - open : 1.0),
                              flows: flows,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (drop)
                    LayoutId(
                      id: _Part.panel,
                      child: Visibility.maintain(
                        visible: menuShown,
                        child: IgnorePointer(
                          ignoring: flows,
                          child: _drop(
                            menu,
                            tau: tau,
                            list: list,
                            open: open,
                            moves: moves,
                          ),
                        ),
                      ),
                    ),
                  if (_sub case final sub? when !flows)
                    LayoutId(
                      id: _Part.sub,
                      child: GlassPanel(
                        thin: .75,
                        child: Glass(
                          shape: const GlassShape.rounded(34),
                          brightness: widget.brightness,
                          child: SizedBox(
                            width: width,
                            child: _rowsOf(
                              [
                                for (final c in sub.items!)
                                  _Item.of(context, c),
                              ],
                              ink: ink,
                              big: big,
                              heading: _Item.of(context, sub),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
              return flows ? GlassGroup.melting(melt: 24, child: stage) : stage;
            },
          ),
        );
      },
    );
  }

  // The capsule: its glass, which grows and lights up under a finger, and its entries; drawing in towards its end as the menu opens.
  Widget _capsule(
    List<_Item> items, {
    required Color ink,
    required double dark,
    required double strong,
    required bool dense,
    required Moves moves,
    required double come,
    required double fade,
    required bool flows,
  }) {
    final words = RawWidgetsLocalizations.of(context),
        seam = _seam.at(dark, strong),
        well = (dense ? _denseWell : _well).at(dark, strong);
    final calm = moves != Moves.all, natural = _seen.barSize;
    Widget bar = RawTextSelectionMenuBar(
      // The chevron opens the menu; the bar only turns its page when the keys move the focus past what it shows.
      nextBuilder: (context, onPressed) => _Chevron(
        way: AxisDirection.right,
        ink: ink,
        well: well,
        name: words.nextPageTooltip,
        onPressed: _expand,
      ),
      previousBuilder: (context, onPressed) => _Chevron(
        way: AxisDirection.left,
        ink: ink,
        well: well,
        name: words.previousPageTooltip,
        onPressed: onPressed,
      ),
      children: [
        for (final (i, e) in items.indexed)
          _Entry(
            label: e.label,
            onPressed: e.items != null
                ? () => _expand(alone: e.of)
                : e.onPressed,
            ink: e.of.isDestructiveAction ? menuRed.at(dark, strong) : ink,
            destructive: e.of.isDestructiveAction,
            seam: i == 0 ? null : seam,
          ),
      ],
    );
    bar = Padding(
      padding: const EdgeInsetsDirectional.only(start: 4.5, end: 4),
      child: bar,
    );
    if (!_open) _words = bar;
    if (flows && natural != null) {
      bar = ClipRect(
        child: OverflowBox(
          minWidth: natural.width,
          maxWidth: natural.width,
          alignment: AlignmentDirectional.centerEnd,
          child: Opacity(opacity: fade, child: bar),
        ),
      );
    } else if (fade < 1) {
      bar = Opacity(opacity: fade.clamp(0, 1), child: bar);
    }
    final glass = Glass(
      brightness: widget.brightness,
      touch: moves.touch(const GlassTouch.bar()),
      child: bar,
    );
    // Coming: out of a little over half its width, in its middle; with less motion only fading in.
    final shown = come.clamp(0.0, 1.0);
    if (come >= 1 - 1e-4 && come <= 1 + 1e-4) return glass;
    return Opacity(
      opacity: math.min(shown * 1.6, 1).toDouble(),
      child: calm
          ? glass
          : Transform.scale(scale: .55 + .45 * come, child: glass),
    );
  }

  // The open menu's glass: where it opens out of the capsule a drop that swells into it, the words stretched with it and coming late.
  Widget _drop(
    Widget menu, {
    required double? tau,
    required bool list,
    required double open,
    required Moves moves,
  }) {
    if (tau != null) {
      final t = tau - _born,
          words = ((tau - .08) / .09).clamp(0.0, 1.0),
          blur = Soft.points(5 * (1 - ((tau - .08) / .11).clamp(0.0, 1.0)));
      final size = _seen.drop?.size ?? Size.zero,
          radius = math.min(34.0, size.shortestSide / 2);
      Widget content = _Fit(natural: _seen.menuSize, child: menu);
      if (blur > .05) {
        content = ImageFiltered(imageFilter: Soft.filter(blur), child: content);
      }
      return Visibility.maintain(
        visible: t > 0,
        child: Glass(
          shape: GlassShape.rounded(radius),
          brightness: widget.brightness,
          child: Opacity(opacity: words, child: content),
        ),
      );
    }
    Widget glass = Glass(
      key: _menuKey,
      shape: const GlassShape.rounded(34),
      brightness: widget.brightness,
      child: _Fit(natural: null, child: menu),
    );
    // Under a submenu it draws back, lower down, and a tap on it puts the submenu away.
    if (_sub != null) {
      final w = _seen.menuSize?.width ?? menuWidth;
      glass = GestureDetector(
        onTap: _shut,
        child: AbsorbPointer(
          child: Transform.translate(
            offset: const Offset(0, _down),
            child: Transform.scale(scale: (w - 8) / w, child: glass),
          ),
        ),
      );
    }
    if (open >= 1) return glass;
    // With less motion, or at a pointer: fading in, and growing out of where it opens from at a pointer.
    return Opacity(
      opacity: open.clamp(0, 1),
      child: moves != Moves.all
          ? glass
          : Transform.scale(
              scale: .4 + .6 * open,
              alignment: _seen.at,
              child: glass,
            ),
    );
  }

  // What lies on the open menu: Cut, Copy and Paste as marks, then the rows; or, opened from the capsule, a submenu's rows under its name.
  Widget _menu(
    List<_Item> items, {
    required Color ink,
    required double width,
    required bool big,
    required bool faded,
  }) {
    final alone = _alone;
    if (alone != null) {
      final words = MediaQuery.textScalerOf(context);
      return SizedBox(
        width: width,
        child: _rowsOf(
          [for (final c in alone.items!) _Item.of(context, c)],
          ink: ink,
          big: big,
          title: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 29 - menuPad,
              end: 29 - menuPad,
              top: 10,
              bottom: words.scale(15),
            ),
            child: Text(
              alone.label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: _title.at(_tones.dark, _tones.strong),
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      );
    }
    final cells = [
          for (final e in items)
            if (e.cell) e,
        ],
        rows = [
          for (final e in items)
            if (!e.cell) e,
        ];
    return SizedBox(
      width: width,
      child: AnimatedOpacity(
        opacity: faded ? .4 : 1,
        duration: const Duration(milliseconds: 150),
        child: _rowsOf(
          rows,
          ink: ink,
          big: big,
          // Apple's panel has no more above its cells than the cells' own (21.3 from the top to the scissors).
          top: cells.isEmpty ? menuPad : 0,
          cells: cells.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final e in cells)
                        Expanded(
                          child: _Cell(
                            label: e.label,
                            glyph: _Glyph.of(e.type)!,
                            ink: ink,
                            onPressed: e.onPressed,
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // The rows, in their groups, with what comes over them: the marks, a submenu's heading, or a submenu's name.
  Widget _rowsOf(
    List<_Item> rows, {
    required Color ink,
    required bool big,
    double top = menuPad,
    Widget? cells,
    _Item? heading,
    Widget? title,
  }) {
    final icons =
        !big && (rows.any((e) => e.icon != null) || (heading?.icon != null));
    final children = <Widget>[];
    int? group;
    for (final e in rows) {
      final g = switch (e.type) {
        ContextMenuButtonType.lookUp || ContextMenuButtonType.searchWeb => 1,
        ContextMenuButtonType.share => 2,
        ContextMenuButtonType.custom => group ?? 0,
        _ => 0,
      };
      if (group != null && g != group) children.add(MenuLine(ink: ink));
      group = g;
      final more = e.items != null;
      children.add(
        MenuRow(
          key: more ? _keys.putIfAbsent(e.of, GlobalKey.new) : null,
          label: e.label,
          icon: icons ? e.icon : null,
          icons: icons,
          onTap: more ? () => _openSub(e.of) : e.onPressed,
          color: ink,
          destructive: e.of.isDestructiveAction,
          more: more ? AxisDirection.right : null,
        ),
      );
    }
    // The field keeps the focus while its menu shows: the menu goes when the field loses it.
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(top: top, bottom: menuPad),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) title,
            if (cells != null) ...[
              cells,
              // As long as those between the rows.
              if (rows.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: menuPad),
                  child: MenuLine(ink: ink, above: 0),
                ),
            ],
            if (rows.isNotEmpty || heading != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: menuPad),
                child: RowsScope(
                  opened: _rows,
                  child: GlassRows(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (heading != null) ...[
                          MenuRow(
                            label: heading.label,
                            icon: icons ? heading.icon : null,
                            icons: icons,
                            onTap: _shut,
                            color: ink,
                            more: AxisDirection.down,
                            strong: true,
                          ),
                          MenuLine(ink: ink),
                        ],
                        ...children,
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum _Part { bar, panel, sub }

// What the layout found, for the frames after it: the capsule's and the menu's places and sizes, where the menu grows from, where the
// glass is drawn now, and where the whole lies on the screen.
class _Seen {
  Rect? bar, menu, drop, shown;
  Size? barSize, menuSize;
  Offset? origin;
  Alignment at = Alignment.center;
}

// The capsule under the selection's line (over it where the keyboard leaves no room), centred on the selection and kept in
// [bounds]; the menu with its end where the capsule's ends, 5 further out, and moved up to clear the keyboard (the capsule 21..358,
// the menu 112..362, its foot 8 over the keyboard). Without a capsule, the menu at the pointer. While the menu opens out of the
// capsule ([tau] seconds in), the capsule draws in towards its end and the menu's glass is the drop's.
class _Stand extends MultiChildLayoutDelegate {
  _Stand({
    required this.anchors,
    required this.bounds,
    required this.rtl,
    required this.list,
    required this.seen,
    required this.tau,
    required this.subTop,
  });

  final TextSelectionToolbarAnchors anchors;
  final Rect bounds;
  final bool rtl, list;
  final _Seen seen;
  final double? tau;
  final double subTop;

  static double _in(double v, double lo, double hi) =>
      v.clamp(lo, math.max(lo, hi));

  Rect _barAt(Size s) {
    final top = anchors.primaryAnchor, under = anchors.secondaryAnchor ?? top;
    final below = under.dy + _off, above = top.dy - _off - s.height;
    final y = below + s.height <= bounds.bottom
        ? below
        : (above >= bounds.top
              ? above
              : _in(below, bounds.top, bounds.bottom - s.height));
    return Offset(
          _in(top.dx - s.width / 2, bounds.left, bounds.right - s.width),
          y,
        ) &
        s;
  }

  Rect _menuAt(Size s, Rect? bar) {
    final top = anchors.primaryAnchor;
    final double x, y;
    final Offset start;
    if (bar != null) {
      x = rtl ? bar.left - 5 : bar.right + 5 - s.width;
      y = bar.top;
      start = Offset(rtl ? bar.left + 22 : bar.right - 22, bar.center.dy);
    } else {
      final flip = rtl
          ? top.dx - s.width < bounds.left
          : top.dx + s.width > bounds.right;
      x = (rtl != flip) ? top.dx - s.width : top.dx;
      y = top.dy + s.height > bounds.bottom ? top.dy - s.height : top.dy;
      start = top;
    }
    final at = Offset(
      _in(x, bounds.left, bounds.right - s.width),
      _in(
        math.min(y, bounds.bottom - s.height),
        bounds.top,
        bounds.bottom - s.height,
      ),
    );
    seen.at = Alignment(
      s.width == 0 ? 0 : ((start.dx - at.dx) / s.width * 2 - 1).clamp(-1, 1),
      s.height == 0 ? 0 : ((start.dy - at.dy) / s.height * 2 - 1).clamp(-1, 1),
    );
    return at & s;
  }

  // The capsule drawing in towards its end (where the chevron is) as the menu opens.
  Rect _drawnIn(Rect bar, double t) {
    final p = math.min(math.pow(t / _collapse, 2), 1).toDouble(),
        w = bar.width - (bar.width - bar.height) * p;
    return rtl
        ? Rect.fromLTWH(bar.left, bar.top, w, bar.height)
        : Rect.fromLTWH(bar.right - w, bar.top, w, bar.height);
  }

  // The drop on its way to being the menu.
  Rect _dropAt(Rect bar, Rect menu, double t) {
    final d = t - _born, end = rtl ? bar.left + 18 : bar.right - 18;
    final from = Rect.fromLTRB(
      rtl ? end : end - 40,
      bar.bottom,
      rtl ? end + 40 : end,
      bar.bottom + 30,
    );
    double go(double a, double b, SpringDescription s) =>
        a + (b - a) * _step(s, d);
    final near = rtl ? (from.left, menu.left) : (from.right, menu.right),
        far = rtl ? (from.right, menu.right) : (from.left, menu.left);
    final n = go(near.$1, near.$2, _sideNear), f = go(far.$1, far.$2, _sideFar);
    return Rect.fromLTRB(
      math.min(n, f),
      go(from.top, menu.top, _top),
      math.max(n, f),
      go(from.bottom, menu.bottom, _foot),
    );
  }

  @override
  void performLayout(Size size) {
    final room = BoxConstraints.loose(bounds.size), t = tau;
    Rect? bar;
    if (hasChild(_Part.bar)) {
      if (t != null && seen.bar != null) {
        bar = seen.bar!;
        final now = _drawnIn(bar, t);
        layoutChild(_Part.bar, BoxConstraints.tight(now.size));
        positionChild(_Part.bar, now.topLeft);
        seen.shown = now;
      } else {
        final s = layoutChild(_Part.bar, room);
        bar = _barAt(s);
        seen
          ..bar = bar
          ..barSize = s
          ..shown = bar;
        positionChild(_Part.bar, bar.topLeft);
      }
    } else {
      bar = seen.bar;
    }
    if (hasChild(_Part.panel)) {
      if (t != null && seen.menu != null && bar != null) {
        final now = _dropAt(bar, seen.menu!, t);
        seen
          ..drop = now
          ..shown = t > _gone ? now : seen.shown;
        layoutChild(_Part.panel, BoxConstraints.tight(now.size));
        positionChild(_Part.panel, now.topLeft);
      } else {
        final s = layoutChild(_Part.panel, room),
            menu = _menuAt(s, list ? null : bar);
        seen
          ..menu = menu
          ..menuSize = s
          ..drop = menu
          ..shown = menu;
        positionChild(_Part.panel, menu.topLeft);
      }
    }
    if (hasChild(_Part.sub)) {
      final s = layoutChild(_Part.sub, room), menu = seen.menu ?? Rect.zero;
      positionChild(
        _Part.sub,
        Offset(
          menu.left,
          _in(
            menu.top + _down + subTop - _up - menuPad,
            bounds.top,
            bounds.bottom - s.height,
          ),
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_Stand old) => true;
}

// Lays its child out at [natural] and draws it stretched to its own size, as the words on the drop; with none, it is its child's size.
class _Fit extends SingleChildRenderObjectWidget {
  const _Fit({required this.natural, super.child});

  final Size? natural;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFit(natural);

  @override
  void updateRenderObject(BuildContext context, _RenderFit renderObject) =>
      renderObject.natural = natural;
}

class _RenderFit extends RenderProxyBox {
  _RenderFit(this._natural);

  Size? _natural;
  set natural(Size? v) {
    if (v == _natural) return;
    _natural = v;
    markNeedsLayout();
  }

  Matrix4? get _stretch {
    final n = _natural;
    if (n == null ||
        n.isEmpty ||
        (size.width - n.width).abs() < 1e-6 &&
            (size.height - n.height).abs() < 1e-6) {
      return null;
    }
    return Matrix4.diagonal3Values(
      size.width / n.width,
      size.height / n.height,
      1,
    );
  }

  @override
  void performLayout() {
    final n = _natural;
    if (n == null) {
      child!.layout(constraints, parentUsesSize: true);
      size = constraints.constrain(child!.size);
    } else {
      child!.layout(BoxConstraints.tight(n));
      size = constraints.biggest;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final m = _stretch;
    if (m == null) return super.paint(context, offset);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      m,
      super.paint,
      oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final m = _stretch;
    if (m != null) transform.multiply(m);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _stretch == null && super.hitTestChildren(result, position: position);
}

// Notes where the menu lies on the screen as it is painted, so that its glass can go on shrinking after the menu has gone.
class _Origin extends SingleChildRenderObjectWidget {
  const _Origin({required this.seen, super.child});

  final _Seen seen;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderOrigin(seen);

  @override
  void updateRenderObject(BuildContext context, _RenderOrigin renderObject) =>
      renderObject.seen = seen;
}

class _RenderOrigin extends RenderProxyBox {
  _RenderOrigin(this.seen);

  _Seen seen;

  @override
  void paint(PaintingContext context, Offset offset) {
    seen.origin = localToGlobal(Offset.zero);
    super.paint(context, offset);
  }
}

// A simulation that waits before it sets off.
class _Late extends Simulation {
  _Late(this.wait, this.of);

  final double wait;
  final Simulation of;

  @override
  double x(double time) => time < wait ? 0 : of.x(time - wait);

  @override
  double dx(double time) => time < wait ? 0 : of.dx(time - wait);

  @override
  bool isDone(double time) => time >= wait && of.isDone(time - wait);
}

// The glass of a menu that has gone, as it shrinks into the selection (frame by frame): 75 ms after the finger that put it away is lifted
// (or after it went, with no finger down) it narrows to .96 of its width in 25 ms, .76 in 70, .46 in 130, .2 in 200 and .13 in 235, then
// is gone; its middle goes towards the middle of the selection, nearly all the way; it clears up within 60 ms, as dark glass turns grey,
// and fades at the end. With less motion it only fades.
class _Ghost {
  const _Ghost({
    required this.rect,
    required this.round,
    required this.to,
    required this.brightness,
    required this.calm,
    required this.fingers,
    required this.words,
  });

  final Rect rect;
  final double? round;
  final Offset to;
  final Brightness? brightness;
  final bool calm;
  final _Fingers fingers;
  // What the glass showed, which shrinks with it and fades in its first 75 ms.
  final Widget? words;
}

// The fingers that rest on the screen, from the menu's coming until its glass has gone: in a slow frame one is lifted after the menu went and before
// its glass is there to wait for it. One that scrolls no longer rests.
class _Fingers extends ChangeNotifier {
  _Fingers() {
    GestureBinding.instance.pointerRouter.addGlobalRoute(_heard);
  }

  bool _hears = true, _menuGone = false;

  // It ends by itself then, as the glass may never be built.
  void _stop() {
    if (!_hears) return;
    _hears = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_heard);
  }

  // How far each has gone.
  final _rest = <int, Offset>{};
  bool get none => _rest.isEmpty;

  // From now on it tells as the last one is lifted, and waits for no other.
  void menuGoes() {
    _menuGone = true;
    if (none) _stop();
  }

  void _heard(PointerEvent e) {
    switch (e) {
      case PointerDownEvent():
        _menuGone ? _rest.clear() : _rest[e.pointer] = Offset.zero;
      case PointerMoveEvent():
        final gone = _rest[e.pointer];
        if (gone == null) return;
        final now = _rest[e.pointer] = gone + e.delta;
        if (now.distance > kTouchSlop) _rest.remove(e.pointer);
      case PointerUpEvent() || PointerCancelEvent():
        _rest.remove(e.pointer);
      default:
        return;
    }
    if (!_menuGone || !none) return;
    _stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}

// The glass going, as Apple's does: after 75 ms, over .245 s, through these shares of its width (seconds, share).
const _ghostWait = .075, _ghostTime = .245;
const _shrink = [
  (0.0, 1.0),
  (.025, .96),
  (.045, .88),
  (.07, .76),
  (.095, .6),
  (.13, .46),
  (.165, .31),
  (.2, .2),
  (.235, .13),
  (.245, .12),
];

double _shrunk(double t) {
  for (var i = 1; i < _shrink.length; i++) {
    final (t1, v1) = _shrink[i];
    if (t <= t1) {
      final (t0, v0) = _shrink[i - 1];
      return v0 + (v1 - v0) * (t - t0) / (t1 - t0);
    }
  }
  return _shrink.last.$2;
}

class _GhostView extends StatefulWidget {
  const _GhostView({required this.ghost, required this.done});

  final _Ghost ghost;
  final VoidCallback done;

  @override
  State<_GhostView> createState() => _GhostViewState();
}

class _GhostViewState extends State<_GhostView>
    with SingleTickerProviderStateMixin {
  late final _t =
      AnimationController(
        vsync: this,
        duration: Duration(
          milliseconds: ((_ghostWait + _ghostTime) * 1000).round(),
        ),
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.done();
      });
  _Fingers get _fingers => widget.ghost.fingers;

  void _go() {
    _fingers.removeListener(_go);
    _t.forward();
  }

  @override
  void initState() {
    super.initState();
    _fingers.none ? _go() : _fingers.addListener(_go);
  }

  @override
  void dispose() {
    _fingers.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.ghost,
        look = lookOf(context, GlassKind.regular, g.brightness),
        dpr = MediaQuery.devicePixelRatioOf(context);
    final box = Overlay.of(context).context.findRenderObject();
    final at = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero)
        : Offset.zero;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final s = math.max(
            _t.value * (_ghostWait + _ghostTime) - _ghostWait,
            0.0,
          );
          final k = g.calm ? 1.0 : _shrunk(s),
              c =
                  Offset.lerp(
                    g.to,
                    g.rect.center,
                    math.pow(k, 1.4).toDouble(),
                  )! -
                  at;
          final rect = Rect.fromCenter(
            center: c,
            width: g.rect.width * k,
            height: g.rect.height * k,
          );
          final clear = (s / .06).clamp(0.0, 1.0),
              fade = g.calm
                  ? 1 - (s / _ghostTime).clamp(0.0, 1.0)
                  : 1 - ((s - .2) / .045).clamp(0.0, 1.0);
          // Its corners round off as it shrinks, towards a capsule.
          final radius = g.round == null
              ? rect.shortestSide / 2
              : math.min(
                  g.round! * k + rect.shortestSide / 2 * (1 - k),
                  rect.shortestSide / 2,
                );
          final words = g.calm ? fade : 1 - (s / .075).clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: rect,
                child: GlassPane(
                  look: look,
                  shape: GlassShape.rounded(radius),
                  dpr: dpr,
                  drop: (
                    stretch: 1,
                    lift: (look.dark ? .1 : .05) * clear,
                    light: 0,
                    finger: Offset.zero,
                    through: .5 * clear,
                    thick: rect.shortestSide,
                  ),
                  share: (glass: fade, words: 0),
                ),
              ),
              if (g.words case final shown? when words > 0)
                Positioned.fromRect(
                  rect: rect,
                  child: ExcludeSemantics(
                    child: ExcludeFocus(
                      child: Opacity(
                        opacity: words,
                        child: FittedBox(
                          fit: BoxFit.fill,
                          child: SizedBox.fromSize(
                            size: g.rect.size,
                            child: shown,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// One entry of the capsule: its label in 15 points, 44 high (62 at accessibility size 2), 16.5 on each side, a hairline at its start
// but on the first (Cut 25.8..82.2, Copy to 150.2, Paste to 220.5).
class _Entry extends StatelessWidget {
  const _Entry({
    required this.label,
    required this.onPressed,
    required this.ink,
    this.destructive = false,
    required this.seam,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color ink;
  // Its label in red, its shade following the glass; see ColourOnGlass.
  final bool destructive;
  final Color? seam;

  Widget _label(Color ink) => Text(
    label,
    maxLines: 1,
    style: TextStyle(fontSize: 15, color: ink, decoration: TextDecoration.none),
  );

  @override
  Widget build(BuildContext context) {
    final high = MediaQuery.textScalerOf(context).scale(15) * 1.2 + 26,
        shown = onPressed == null ? ink.withValues(alpha: ink.a * .3) : ink;
    return RawButton(
      reach: ownReach,
      onPressed: onPressed,
      builder: (context, states, child) => CustomPaint(
        painter: _Seam(seam, Directionality.of(context)),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: ink.withValues(
              alpha: states.contains(WidgetState.pressed)
                  ? .1
                  : (hoverShown(context, states) ||
                            states.contains(WidgetState.focused)
                        ? .06
                        : 0),
            ),
          ),
          child: child,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: high),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.5, vertical: 4),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: destructive
                ? ColourOnGlass(
                    colour: menuRed,
                    opacity: onPressed == null ? .3 : 1,
                    builder: (ink) => _label(ink),
                  )
                : _label(shown),
          ),
        ),
      ),
    );
  }
}

class _Seam extends CustomPainter {
  const _Seam(this.color, this.direction);

  final Color? color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final color = this.color;
    if (color == null) return;
    final x = direction == TextDirection.rtl ? size.width - .33 : .33,
        half = size.height * .2;
    canvas.drawLine(
      Offset(x, size.height / 2 - half),
      Offset(x, size.height / 2 + half),
      Paint()
        ..color = color
        ..strokeWidth = .66,
    );
  }

  @override
  bool shouldRepaint(_Seam old) =>
      old.color != color || old.direction != direction;
}

// The capsule's chevron: in a circle 8 smaller than the entries are high (36 in 44, 54 in 62), 4 from the capsule's end.
class _Chevron extends StatelessWidget {
  const _Chevron({
    required this.way,
    required this.ink,
    required this.well,
    required this.name,
    required this.onPressed,
  });

  final AxisDirection way;
  final Color ink, well;
  final String name;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context),
        side = scaler.scale(15) * 1.2 + 18;
    return RawButton(
      reach: ownReach,
      onPressed: onPressed,
      semanticLabel: name,
      builder: (context, states, child) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Container(
          width: side,
          height: side,
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: Color.alphaBlend(
              ink.withValues(
                alpha: states.contains(WidgetState.pressed)
                    ? .08
                    : (states.contains(WidgetState.focused) ? .05 : 0),
              ),
              well,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
      // Its lines thicken with the text, as Apple's (5.7 across at accessibility size 2, 2.7 at the usual size).
      child: MenuChevron(
        way: way,
        color: ink,
        height: scaler.scale(11),
        weight: 2 * scaler.scale(11) / 11,
      ),
    );
  }
}

// One of the open menu's marks over its label: Cut, Copy or Paste, a third of its width, 77 high (78 by 77, the mark around 26 under
// its top, the label 13 points).
class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.glyph,
    required this.ink,
    required this.onPressed,
  });

  final String label;
  final _Glyph glyph;
  final Color ink;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final shown = onPressed == null ? ink.withValues(alpha: ink.a * .3) : ink,
        scaler = MediaQuery.textScalerOf(context);
    return RawButton(
      reach: ownReach,
      onPressed: onPressed,
      builder: (context, states, child) => DecoratedBox(
        decoration: ShapeDecoration(
          shape: GlassRoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          color: ink.withValues(
            alpha: states.contains(WidgetState.pressed)
                ? .08
                : (hoverShown(context, states) ||
                          states.contains(WidgetState.focused)
                      ? .05
                      : 0),
          ),
        ),
        child: child,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 77),
        child: Padding(
          padding: const EdgeInsets.only(top: 16.5, bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: scaler.scale(24),
                child: CustomPaint(painter: _Draw(glyph, shown)),
              ),
              const SizedBox(height: 3.5),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: shown,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Glyph {
  cut,
  copy,
  paste,
  word,
  all,
  lookUp,
  search,
  share,
  camera,
  bin;

  static _Glyph? of(ContextMenuButtonType type) => switch (type) {
    ContextMenuButtonType.cut => cut,
    ContextMenuButtonType.copy => copy,
    ContextMenuButtonType.paste => paste,
    ContextMenuButtonType.selectAll => all,
    ContextMenuButtonType.lookUp => lookUp,
    ContextMenuButtonType.searchWeb => search,
    ContextMenuButtonType.share => share,
    ContextMenuButtonType.liveTextInput => camera,
    ContextMenuButtonType.delete => bin,
    ContextMenuButtonType.custom => null,
  };
}

// A row's mark, in the row's icon colour and size.
class _Mark extends StatelessWidget {
  const _Mark(this.glyph);

  final _Glyph glyph;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        side = MediaQuery.textScalerOf(context).scale(theme.size ?? 20);
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _Draw(glyph, theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

// The marks, drawn in lines a thirteenth of their size.
class _Draw extends CustomPainter {
  const _Draw(this.glyph, this.color);

  final _Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s / 13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    RRect box(double l, double t, double r, double b, double radius) =>
        RRect.fromLTRBR(
          l * s,
          t * s,
          r * s,
          b * s,
          Radius.circular(radius * s),
        );
    switch (glyph) {
      case _Glyph.cut:
        canvas
          ..drawCircle(p(.2, .32), .12 * s, line)
          ..drawCircle(p(.2, .68), .12 * s, line)
          ..drawLine(p(.3, .39), p(.92, .74), line)
          ..drawLine(p(.3, .61), p(.92, .26), line);
      case _Glyph.copy:
        canvas
          ..drawPath(
            Path()
              ..moveTo(.36 * s, .2 * s)
              ..lineTo(.36 * s, .14 * s)
              ..arcToPoint(p(.42, .08), radius: Radius.circular(.06 * s))
              ..lineTo(.78 * s, .08 * s)
              ..arcToPoint(p(.84, .14), radius: Radius.circular(.06 * s))
              ..lineTo(.84 * s, .64 * s)
              ..arcToPoint(p(.78, .7), radius: Radius.circular(.06 * s))
              ..lineTo(.7 * s, .7 * s),
            line,
          )
          ..drawRRect(box(.18, .26, .66, .9, .07), line);
      case _Glyph.paste:
        canvas
          ..drawRRect(box(.4, .08, .84, .7, .07), fill)
          ..drawRRect(
            box(.18, .26, .62, .9, .07),
            Paint()..color = const Color(0x00000000),
          )
          ..drawRRect(box(.18, .26, .62, .9, .07), line);
      case _Glyph.word:
        // A word between the two knobs of its selection.
        canvas
          ..drawLine(p(.18, .3), p(.18, .84), line)
          ..drawCircle(p(.18, .18), .085 * s, fill)
          ..drawLine(p(.82, .16), p(.82, .7), line)
          ..drawCircle(p(.82, .82), .085 * s, fill)
          ..drawRect(Rect.fromLTRB(.34 * s, .36 * s, .66 * s, .64 * s), fill);
      case _Glyph.all:
        for (final (x, y, dx, dy) in [
          (.14, .14, 1, 1),
          (.86, .14, -1, 1),
          (.14, .86, 1, -1),
          (.86, .86, -1, -1),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(x * s, (y + dy * .2) * s)
              ..lineTo(x * s, y * s)
              ..lineTo((x + dx * .2) * s, y * s),
            line,
          );
        }
        canvas.drawRect(
          Rect.fromLTRB(.34 * s, .34 * s, .66 * s, .66 * s),
          fill,
        );
      case _Glyph.lookUp:
        canvas
          ..drawCircle(p(.5, .5), .4 * s, line)
          ..drawCircle(p(.5, .31), .055 * s, fill)
          ..drawLine(p(.5, .46), p(.5, .7), line);
      case _Glyph.search:
        canvas
          ..drawCircle(p(.43, .43), .28 * s, line)
          ..drawLine(p(.63, .63), p(.86, .86), line);
      case _Glyph.share:
        canvas
          ..drawPath(
            Path()
              ..moveTo(.36 * s, .38 * s)
              ..lineTo(.22 * s, .38 * s)
              ..lineTo(.22 * s, .9 * s)
              ..lineTo(.78 * s, .9 * s)
              ..lineTo(.78 * s, .38 * s)
              ..lineTo(.64 * s, .38 * s),
            line,
          )
          ..drawLine(p(.5, .08), p(.5, .6), line)
          ..drawPath(
            Path()
              ..moveTo(.36 * s, .21 * s)
              ..lineTo(.5 * s, .08 * s)
              ..lineTo(.64 * s, .21 * s),
            line,
          );
      case _Glyph.camera:
        for (final (x, y, dx, dy) in [
          (.1, .16, 1, 1),
          (.9, .16, -1, 1),
          (.1, .84, 1, -1),
          (.9, .84, -1, -1),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(x * s, (y + dy * .16) * s)
              ..lineTo(x * s, y * s)
              ..lineTo((x + dx * .16) * s, y * s),
            line,
          );
        }
        for (final y in [.38, .5, .62]) {
          canvas.drawLine(p(.3, y), p(y == .62 ? .55 : .7, y), line);
        }
      case _Glyph.bin:
        canvas
          ..drawLine(p(.14, .24), p(.86, .24), line)
          ..drawLine(p(.38, .12), p(.62, .12), line)
          ..drawRRect(box(.24, .24, .76, .92, .07), line);
    }
  }

  @override
  bool shouldRepaint(_Draw old) => old.glyph != glyph || old.color != color;
}
