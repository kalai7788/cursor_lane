import 'package:flutter_test/flutter_test.dart';
import 'package:cursor_lane/cursor_lane.dart';

void main() {
  test('deduplicates items and stops cursor loops', () async {
    final lane = CursorLane<int>(id: (i) => i, fetch: (c) async =>
      (items: [1, 1, 2], next: 'same'));
    await lane.loadMore();
    expect(lane.items, [1, 2]);
    await lane.loadMore();
    expect(lane.error, isA<StateError>());
    expect(lane.loading, isFalse);
    lane.dispose();
  });
}
