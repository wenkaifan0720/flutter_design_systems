// The example's first app: a list of books and a button that adds one.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: avoid_relative_lib_imports
import '../example/lib/main.dart';

void main() {
  testWidgets('the add button adds a book and says so', (tester) async {
    await tester.pumpWidget(const BooksApp());
    await tester.pumpAndSettle();
    expect(find.byType(ComicListTile), findsNWidgets(3));

    await tester.tap(find.bySemanticsLabel('Add a book'));
    await tester.pump();
    expect(find.byType(ComicListTile), findsNWidgets(4));
    expect(
      find.textContaining('Added Book 4', findRichText: true),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
