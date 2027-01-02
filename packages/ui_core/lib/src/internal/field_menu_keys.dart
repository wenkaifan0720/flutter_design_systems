/// The keyboard in the menu of a text field. Not exported.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../type_to_find.dart';
import 'announce.dart';
import 'cancel_key.dart';
import 'key_owner.dart';

/// A button in the menu of a text field, which its keys highlight and press.
abstract interface class FieldMenuButton {
  /// Where it is built.
  BuildContext get context;

  /// Whether it can be pressed.
  bool get canPress;

  /// What a screen reader says for it, or null for the text in it.
  String? get name;

  /// Shows it as the focused one, or no longer.
  void highlight(bool on);

  /// Presses it.
  void press();
}

/// Moves the highlight in the menu of a text field that a key has opened.
///
/// The focus stays in the field: without it the field would close its menu, and
/// tell the app that the user is done with it.
class FieldMenuKeys {
  /// Keys that close the menu with [close].
  FieldMenuKeys({required this.isEmpty, required this.close});

  /// Whether the menu has no items, so that nothing shows.
  final ValueGetter<bool> isEmpty;

  /// Closes the menu.
  final VoidCallback close;

  final Set<FieldMenuButton> _buttons = {};
  final RawTypedLetters _letters = RawTypedLetters(inMenu: true);
  FieldMenuButton? _at;
  // The menu that shows, and whether a key opened one that is still to come.
  Object? _menu;
  bool _coming = false;
  bool _open = false;
  bool _moved = false;
  bool _waiting = false;

  /// Whether the menu shows, whatever has opened it.
  bool get isShown => _menu != null;

  /// Whether a key has opened the menu and it is still open.
  bool get isOpen => _open;

  /// Tells that a key opens the menu.
  void opened() {
    _open = _coming = true;
    _moved = false;
    _settle();
  }

  // The [menu] shows. One that a pointer opened has no keys.
  void _shown(Object menu) {
    _menu = menu;
    if (!_coming) _open = false;
    _coming = false;
  }

  // Not when another menu has taken the place of [menu].
  void _closed(Object menu) {
    if (!identical(_menu, menu)) return;
    _menu = null;
    _open = false;
  }

  /// Adds [button], which the menu shows.
  void add(FieldMenuButton button) {
    if (_buttons.add(button)) _settle();
  }

  /// Takes [button] out again.
  void remove(FieldMenuButton button) {
    _buttons.remove(button);
    if (!identical(_at, button)) return;
    _at = null;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => button.highlight(false),
    );
    _settle();
  }

  /// Stops the wait for more letters.
  void dispose() => _letters.dispose();

  // The first item is highlighted once the menu is laid out, and again when
  // the clipboard has brought one before it or the highlighted one has gone.
  void _settle() {
    if (!_open || _waiting) return;
    _waiting = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _waiting = false;
      // The field has shown no menu.
      if (_coming) _open = _coming = false;
      if (_open && (!_moved || _at == null)) _go(_inOrder.firstOrNull);
    });
  }

  void _go(FieldMenuButton? to) {
    if (identical(to, _at)) return;
    _at?.highlight(false);
    _at = to;
    if (to == null) return;
    to.highlight(true);
    rawAnnounce(to.context, _nameOf(to));
  }

  // The buttons that can be pressed, as one reads them.
  List<FieldMenuButton> get _inOrder {
    final places = <FieldMenuButton, Rect>{
      for (final button in _buttons)
        if (button.canPress)
          if (button.context.findRenderObject() case final RenderBox box
              when box.attached && box.hasSize)
            button: box.localToGlobal(Offset.zero) & box.size,
    };
    return places.keys.toList()..sort((a, b) {
      final (one, other) = (places[a]!, places[b]!);
      if (one.bottom <= other.center.dy || other.bottom <= one.center.dy) {
        return one.top.compareTo(other.top);
      }
      return _isRtl(a.context)
          ? other.right.compareTo(one.right)
          : one.left.compareTo(other.left);
    });
  }

  static bool _isRtl(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  static String _nameOf(FieldMenuButton button) {
    if (button.name case final name?) return name;
    final text = StringBuffer();
    void read(RenderObject object) {
      if (object is RenderParagraph) text.write(object.text.toPlainText());
      object.visitChildren(read);
    }

    button.context.findRenderObject()?.visitChildren(read);
    return text.toString();
  }

  /// What [event] does in the open menu.
  KeyEventResult onKeyEvent(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (isEmpty()) {
      close();
      return KeyEventResult.ignored;
    }
    if (pressesCancel(event)) {
      close();
      return KeyEventResult.handled;
    }
    final key = event.logicalKey;
    // Shift, Control and the like by themselves.
    if (key.synonyms.isNotEmpty) return KeyEventResult.ignored;
    if (opensContextMenu(event)) {
      close();
      return KeyEventResult.handled;
    }
    // Tab goes on from the field, and a shortcut does what it does there.
    if (key == LogicalKeyboardKey.tab || isShortcutHeld) {
      close();
      return KeyEventResult.ignored;
    }
    // A menu of the app's own, without a button that the keys can press.
    if (_buttons.isEmpty) return KeyEventResult.ignored;
    final buttons = _inOrder;
    final from = _at == null ? -1 : buttons.indexOf(_at!);
    final rtl = _at != null && _isRtl(_at!.context);
    int? to;
    if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      to = from + 1;
    } else if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      to = from < 0 ? -1 : from - 1;
    } else if (key == LogicalKeyboardKey.home) {
      to = 0;
    } else if (key == LogicalKeyboardKey.end) {
      to = -1;
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _at?.press();
      return KeyEventResult.handled;
    } else if (RawTypedLetters.letterOf(event) case final letter?) {
      to = _letters.next(letter, [
        for (final button in buttons) _nameOf(button).trim(),
      ], from);
      if (to == null) return KeyEventResult.handled;
    } else {
      return KeyEventResult.ignored;
    }
    if (buttons.isNotEmpty) {
      _moved = true;
      _go(buttons[to % buttons.length]);
    }
    return KeyEventResult.handled;
  }
}

/// The menu of a text field, with its buttons in the reach of [keys].
class FieldMenu extends StatefulWidget {
  /// Puts the buttons in [child] in the reach of [keys].
  const FieldMenu({super.key, required this.keys, required this.child});

  /// What the keyboard does in the menu.
  final FieldMenuKeys keys;

  /// The menu.
  final Widget child;

  /// The [keys] of the menu round [context], or null.
  static FieldMenuKeys? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FieldMenuScope>()?.keys;

  @override
  State<FieldMenu> createState() => _FieldMenuState();
}

class _FieldMenuState extends State<FieldMenu> {
  @override
  void initState() {
    super.initState();
    widget.keys._shown(this);
  }

  @override
  void dispose() {
    widget.keys._closed(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _FieldMenuScope(keys: widget.keys, child: widget.child);
}

/// Takes the buttons in [child] out of the reach of the keyboard while it is
/// [hidden], as on another page of the menu.
class FieldMenuPart extends StatelessWidget {
  /// Takes the buttons in [child] in or out.
  const FieldMenuPart({super.key, required this.hidden, required this.child});

  /// Whether it doesn't show.
  final bool hidden;

  /// Some of the menu.
  final Widget child;

  @override
  Widget build(BuildContext context) => _FieldMenuScope(
    keys: hidden ? null : FieldMenu.maybeOf(context),
    child: child,
  );
}

class _FieldMenuScope extends InheritedWidget {
  const _FieldMenuScope({required this.keys, required super.child});

  final FieldMenuKeys? keys;

  @override
  bool updateShouldNotify(_FieldMenuScope oldWidget) => keys != oldWidget.keys;
}
