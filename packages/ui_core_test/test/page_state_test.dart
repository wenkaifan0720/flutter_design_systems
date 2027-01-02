// testPageKeepsState passes for a frame whose page keeps its state beside a list
// and under a bar.
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/page_state.dart';

void main() {
  testPageKeepsState(
    app: (home) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: WidgetsBinding.instance.platformDispatcher.views.first,
        child: home,
      ),
    ),
    pages: {'a frame': (body) => _Frame(body: body)},
  );
}

class _Frame extends StatefulWidget {
  const _Frame({required this.body});

  final Widget body;

  @override
  State<_Frame> createState() => _FrameState();
}

class _FrameState extends State<_Frame> {
  final GlobalKey _page = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final page = Expanded(
      child: KeyedSubtree(key: _page, child: widget.body),
    );
    return MediaQuery.sizeOf(context).width < 600
        ? Column(children: [page, const SizedBox(height: 56)])
        : Row(children: [const SizedBox(width: 240), page]);
  }
}
