import 'package:flutter/widgets.dart';

import 'files_stub.dart'
    if (dart.library.js_interop) 'files_web.dart'
    as platform;
import 'models.dart';

/// Asks for files to attach, as a file chooser does: none when Maya cancels.
typedef FilePicking = Future<List<PickedFile>> Function();

/// The device's file chooser: a browser's, on the web. Elsewhere there is
/// none, and it gives no files.
Future<List<PickedFile>> chooseFiles() => platform.chooseFiles();

/// Whether files dragged from the desktop can be let go on a
/// [FileDropTarget]: on the web, where the browser hands them over, unless
/// [debugTakesDroppedFiles] says otherwise.
bool get takesDroppedFiles =>
    debugTakesDroppedFiles ?? platform.takesDroppedFiles;

/// Stands in for the platform in [takesDroppedFiles] while a test runs: true
/// shows the app as the web build does, false as it does away from the web.
/// Null, as it starts, asks the platform. A test that sets it resets it.
@visibleForTesting
bool? debugTakesDroppedFiles;

/// Whether the app can show a picture of the file [name]: the formats a
/// browser reads, not HEIC.
bool showsPicture(String name) => const {
  'jpg',
  'jpeg',
  'png',
  'webp',
  'gif',
  'bmp',
}.contains(name.split('.').last.toLowerCase());

/// Takes files let go on it, dragged from the desktop, where the app can
/// ([takesDroppedFiles]). [builder] hears whether files are over it, for the
/// target to light as a drop zone does. A file let go anywhere else in the
/// app does nothing, rather than the browser opening it in the app's place.
class FileDropTarget extends StatefulWidget {
  const FileDropTarget({
    super.key,
    required this.onDrop,
    required this.builder,
  });

  /// The files let go on it.
  final ValueChanged<List<PickedFile>> onDrop;

  /// The target; [over] while files are dragged over it.
  final Widget Function(BuildContext context, bool over) builder;

  @override
  State<FileDropTarget> createState() => _FileDropTargetState();
}

class _FileDropTargetState extends State<FileDropTarget>
    implements platform.DropTarget {
  bool _over = false;

  @override
  void initState() {
    super.initState();
    platform.drops.add(this);
  }

  @override
  void dispose() {
    platform.drops.remove(this);
    super.dispose();
  }

  @override
  bool contains(Offset point) {
    final box = mounted ? context.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) return false;
    return (box.localToGlobal(Offset.zero) & box.size).contains(point);
  }

  @override
  set over(bool value) {
    if (value != _over && mounted) setState(() => _over = value);
  }

  @override
  void drop(List<PickedFile> files) {
    if (mounted && files.isNotEmpty) widget.onDrop(files);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _over);
}
