# cursor_lane

Load a cursor-based feed without repeating rows. Pull-to-refresh can supersede an older page request without letting it replace the new data.

## Install from GitHub

Add to pubspec.yaml and run **flutter pub get**.

```yaml
dependencies:
  cursor_lane:
    git:
      url: https://github.com/kalai7788/cursor_lane.git
```

## Example

```dart
import 'package:cursor_lane/cursor_lane.dart';

Future<void> loadFeed() async {
  final feed = CursorLane<int>(
    id: (item) => item,
    fetch: (cursor) async => cursor == null
        ? (items: [10, 11], next: 'page2')
        : (items: [11, 12], next: null),
  );
  await feed.refresh();
  if (feed.hasMore) await feed.loadMore();
  print(feed.items); // [10, 11, 12]
  feed.dispose();
}
```

## Integration notes

Bind a ListenableBuilder to one controller per feed. Use loading, hasMore and error for the footer. Return null as the last cursor. A repeated cursor sets a StateError. For pull-to-refresh on short lists use AlwaysScrollableScrollPhysics. Dispose the controller when leaving the screen.

## Development

Flutter 3.19+ and Dart 3.3+. Run `flutter pub get`, `flutter analyze` and `flutter test`.

MIT · [Kalaiyarasu](https://github.com/kalai7788)
