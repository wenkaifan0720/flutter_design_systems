import 'package:comic_ui/comic_ui.dart';
import 'package:stint_comic/stint_comic.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintComic(launch: launch, repository: repository),
    // In a test's own square letters a name is twice as wide, and is set smaller.
    loadFonts: comicLoadFonts,
  );
}
