import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show liesInGlassBar;
import 'menu.dart';
import 'menu_item.dart';
import 'opened_by.dart' show openedByKeys;
import 'over_all.dart' show navigatorOver;
import 'sizes.dart' show GlassSizes;
import 'source.dart';
import 'stay_route.dart';

/// Opens a menu of [items], or of what [itemBuilder] gives, out of the widget at [context], and ends once the menu closes: after the item that
/// was chosen has been called, or after a tap beside it, Escape or the system's back.
///
/// Give one of the two. With [itemBuilder] the menu asks for its rows again after one of them was chosen that leaves it open
/// ([GlassMenuItem.closeOnActivate]), and shows what they are now, as which of them is checked. With [items] they stay as they are.
///
/// It is for a menu that something other than its button opens, as a row's own key, a shortcut or a link in a text. A button that has a menu
/// is a [GlassMenu], and a long press on a card or a picture a `GlassContextMenu`.
///
/// The menu is the same as a [GlassMenu]'s: on an iPhone and an iPad glass that grows out of the widget and goes back into it, with a Mac's
/// sizes a Mac's menu under it. [semanticLabel] is what a screen reader calls it. With [fixedOrder] the rows keep their order
/// from the top down, also where the menu opens upwards.
///
/// On an iPhone and an iPad the widget becomes the menu: it isn't on the page while the menu is out, and is there again as the menu folds in.
/// That is so where the widget at [context] is a button of glass, a `GlassButton.plain` or a [GlassSource], with nothing beside it. Put a card,
/// a picture or a row in a [GlassSource] for it. The menu opens out of any other widget too, which then stays where it is, as every button
/// does on a Mac.
///
/// [items] are its rows. [brightness] is light or dark glass; the platform's when null.
///
/// ```dart
/// GlassListRow(
///   title: const Text('Kyoto'),
///   trailing: Builder(
///     builder: (context) => GlassButton.plain(
///       semanticLabel: 'More',
///       icon: const Icon(Symbols.more_horiz),
///       onPressed: () => showGlassMenu(
///         context,
///         semanticLabel: 'Kyoto',
///         items: [
///           GlassMenuItem(label: 'Rename', onPressed: rename),
///           GlassMenuItem(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///         ],
///       ),
///     ),
///   ),
/// )
/// ```
Future<void> showGlassMenu(
  BuildContext context, {
  List<GlassMenuItem>? items,
  List<GlassMenuItem> Function(BuildContext context)? itemBuilder,
  bool fixedOrder = false,
  String? semanticLabel,
  Brightness? brightness,
}) {
  assert(
    (items == null) != (itemBuilder == null),
    'showGlassMenu takes items or an itemBuilder, one of the two.',
  );
  var rows = items ?? itemBuilder!(context);
  final (navigator, look) = navigatorOver(context);
  final keys = openedByKeys(context),
      desk = GlassSizes.isDesktopOf(context),
      bar = liesInGlassBar(context),
      own = Navigator.maybeOf(context),
      page = _shownBy(own);
  // What the widget lays out. It may be on its way out while others are built, and can't be asked then.
  var box = context.findRenderObject();
  RenderBox? asker() {
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      box = context.mounted ? context.findRenderObject() : null;
    }
    return switch (box) {
      final RenderBox box when box.attached && box.hasSize => box,
      _ => null,
    };
  }

  late final StayRoute<void> route;
  // A Mac's menu leaves its button where it is. A page that has been left takes its button with it. So does one that another page has come over
  // on a navigator under the menu's, as the menu would stand over that; on the menu's own the page that comes covers both.
  Source? from() {
    final top = route.isActive || own == navigator ? page : _shownBy(own),
        left = !(page?.isActive ?? true) || top != page && top is! PopupRoute,
        all = desk || left ? null : asker();
    return switch (all == null ? null : sourceIsAll(all)) {
      null => null,
      final source => (box: source, bar: bar, over: false),
    };
  }

  return navigator.push(
    route = StayRoute<void>(
      look: look,
      bars: false,
      // What it came out of swings a little as it is back.
      goes: const Duration(milliseconds: 800),
      builder: (open, onOpenChanged) => _At(
        place: () => from()?.box ?? asker(),
        stage: navigator.overlay!.context,
        child: StatefulBuilder(
          builder: (_, setState) => GlassMenu.internal(
            items: rows,
            onStayed: itemBuilder == null
                ? null
                : () {
                    if (context.mounted) {
                      setState(() => rows = itemBuilder(context));
                    }
                  },
            fixedOrder: fixedOrder,
            semanticLabel: semanticLabel,
            brightness: brightness,
            glass: false,
            button: false,
            shown: open,
            onShownChanged: onOpenChanged,
            from: from,
            keys: keys,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

// The route on top. Not with ModalRoute.of, which has the widget built again as a menu is laid over its page.
Route<Object?>? _shownBy(NavigatorState? navigator) {
  Route<Object?>? top;
  navigator?.popUntil((route) {
    top = route;
    return true;
  });
  return top;
}

// Lays [child] where [place] lies on [stage], also once the screen has turned.
class _At extends StatefulWidget {
  const _At({required this.place, required this.stage, required this.child});

  // Null where it has gone.
  final ValueGetter<RenderBox?> place;
  final BuildContext stage;
  final Widget child;

  @override
  State<_At> createState() => _AtState();
}

class _AtState extends State<_At> {
  late Rect _place = _found()!;
  Size? _screen;

  Rect? _found() => switch (widget.place()) {
    final box? when widget.stage.mounted => boxIn(
      box,
      widget.stage.findRenderObject()!,
    ),
    _ => null,
  };

  // As it closes the page may have scrolled under it.
  @override
  void didUpdateWidget(_At old) {
    super.didUpdateWidget(old);
    _place = _found() ?? _place;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    if (_screen != null && screen != _screen) {
      // The page is laid out for the new screen in this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final place = mounted ? _found() : null;
        if (place != null) setState(() => _place = place);
      });
    }
    _screen = screen;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [Positioned.fromRect(rect: _place, child: widget.child)],
  );
}
