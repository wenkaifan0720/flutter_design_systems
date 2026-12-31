// testTypedLetters on a menu and testTreeLetters on a tree, both drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  testTypedLetters(
    app: _app,
    menu: (items, onChosen) => RawPopover(
      arrowKeyNavigation: true,
      anchorBuilder: (context, anchor) => RawButton(
        onPressed: anchor.toggle,
        builder: (context, _, _) => const Text('Sort'),
      ),
      overlayBuilder: (context, info) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            RawButton(
              onPressed: () => onChosen(item),
              builder: (context, _, _) =>
                  SizedBox(width: 120, height: 36, child: Text(item)),
            ),
        ],
      ),
    ),
  );
  testTreeLetters(app: _app, tree: _Tree.new);
}

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

class _Tree extends StatefulWidget {
  const _Tree(this.folder, this.inside);

  final String folder;
  final List<String> inside;

  @override
  State<_Tree> createState() => _TreeState();
}

class _TreeState extends State<_Tree> {
  late final _controller = RawTreeController<String>(
    roots: [widget.folder],
    childrenOf: (node) => node == widget.folder ? widget.inside : const [],
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 300,
    child: RawTree<String>(
      controller: _controller,
      labelOf: (node) => node,
      rowBuilder: (context, item) =>
          SizedBox(height: 40, child: Text(item.row.node)),
    ),
  );
}
