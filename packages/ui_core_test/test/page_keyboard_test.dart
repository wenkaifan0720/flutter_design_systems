// testPageKeyboard on a page and a shell drawn as plainly as they can be: a
// design system that adds only the order of Tab passes. testSheetKeyboard on
// ui_core's bare sheet.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/page_keyboard.dart';

class _Page extends StatelessWidget {
  const _Page({required this.body, this.footer, this.scroll = false});

  final Widget body;
  final Widget? footer;
  final bool scroll;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: RawAboveKeyboard(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(child: scroll ? SingleChildScrollView(child: body) : body),
            ?footer,
          ],
        ),
      ),
    ),
  );
}

Widget _shell(Widget body, {bool resize = false}) => RawAdaptiveShell(
  resizeToAvoidBottomInset: resize,
  destinations: const [
    RawNavigationDestination(label: 'Books', icon: SizedBox()),
    RawNavigationDestination(label: 'Add', icon: SizedBox()),
  ],
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  destinationBuilder: (context, destination, details) =>
      SizedBox(height: 56, child: Center(child: Text(destination.label))),
  navigationBuilder: (context, details) => SafeArea(
    top: false,
    child: details.mode == RawNavigationMode.bar
        ? Row(
            children: [
              for (final d in details.destinations) Expanded(child: d),
            ],
          )
        : SizedBox(width: 200, child: Column(children: details.destinations)),
  ),
  body: body,
);

class _Field extends StatefulWidget {
  const _Field();

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditableText(
    controller: _text,
    focusNode: _focus,
    style: const TextStyle(fontSize: 16, color: Color(0xFF000000)),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF000000),
  );
}

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, _) => Overlay.wrap(
    child: FocusTraversalGroup(
      policy: RawReadingOrderTraversalPolicy(),
      child: home,
    ),
  ),
);

void main() {
  // The page makes the room.
  testPageKeyboard(
    app: _app,
    page: (body) => _Page(body: body),
    overTabBar: (body) => _shell(_Page(body: body)),
    field: const _Field(),
    footerPage: (body, footer) =>
        _Page(body: body, footer: footer, scroll: true),
  );
  // The shell makes it.
  testPageKeyboard(
    app: _app,
    page: (body) => _Page(body: body),
    overTabBar: (body) => _shell(body, resize: true),
    field: const _Field(),
  );

  testSheetKeyboard(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    open: (context, builder) => Navigator.of(context).push(
      RawBottomSheetRoute<void>(
        useSafeArea: true,
        builder: (context, details) => ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: SingleChildScrollView(
            controller: details.scrollController,
            child: builder(context),
          ),
        ),
      ),
    ),
    field: const _Field(),
  );
}
