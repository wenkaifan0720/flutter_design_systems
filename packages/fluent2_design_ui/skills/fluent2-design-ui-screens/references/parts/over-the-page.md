# Over the page

## `showFluent2Dialog`

Shows a dialog and gives back its answer.

`showFluent2Dialog<T>(context, …)` gives `Future<T?>`: Opens a `Fluent2Dialog` over the app and returns what it is closed with; null when the user closes it another way.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Set `isAlert` for a warning, so that a screen reader says so.

## `showFluent2Sheet`

Shows a panel at the side of the window.

`showFluent2Sheet<T>(context, …)` gives `Future<T?>`: Opens a panel at the side of the window and returns what it is closed with; null when the user closes it another way.

- `BuildContext context`: A context inside the app.
- `required Widget Function(BuildContext, void Function()) builder`: `builder` gets a function that closes it.
- `RawSheetEdge edge = RawSheetEdge.end`: `edge` is the side of the window it is at.
- `double width = Fluent2ChromeMetrics.drawerWidth`: It is `width` wide, less in a narrow window.

## Its pieces

`RawSheetEdge`: `start`, `end`
