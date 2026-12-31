import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Whether nothing between [part] and the [page] it is on hides it, as tabs do with the pages that aren't chosen. Not exported.
bool inSight(BuildContext part, {required Element page}) {
  var shows = true;
  part.visitAncestorElements((element) {
    if (element.widget case Visibility(visible: false)) shows = false;
    return shows && element != page;
  });
  final top = page.renderObject;
  for (RenderObject at = part.findRenderObject()!; shows && at != top;) {
    final over = at.parent;
    if (over == null || !over.paintsChild(at)) return false;
    // Of several children a parent may draw one alone, as tabs and the pages of a Navigator do.
    if (over
        is ContainerRenderObjectMixin<
          RenderObject,
          ContainerParentDataMixin<RenderObject>
        >) {
      shows = false;
      over.visitChildrenForSemantics((child) => shows |= child == at);
    }
    at = over;
  }
  return shows;
}
