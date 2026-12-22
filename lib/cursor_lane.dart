import 'package:flutter/foundation.dart';

/// One cursor page. A null cursor ends the feed.
typedef LanePage<T> = ({List<T> items, String? next});

/// Own one controller per feed and dispose it with the screen.
class CursorLane<T> extends ChangeNotifier {
  CursorLane({required this.fetch, required this.id});
  final Future<LanePage<T>> Function(String? cursor) fetch;
  final Object Function(T item) id;
  final _seen = <String>{};
  Map<Object,T> _rows = {};
  String? _cursor;
  int _generation = 0;
  bool _busy = false, _done = false, _closed = false;
  Object? _error;

  List<T> get items => List.unmodifiable(_rows.values);
  bool get loading => _busy;
  bool get hasMore => !_done;
  Object? get error => _error;

  Future<void> loadMore() => _load(false);
  Future<void> refresh() => _load(true);

  Future<void> _load(bool reset) async {
    if (_closed || (!reset && (_busy || _done))) return;
    final ticket = ++_generation;
    final cursor = reset ? null : _cursor;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final page = await fetch(cursor);
      if (ticket != _generation) return;
      if (!reset && page.next != null && _seen.contains(page.next)) {
        throw StateError('Server repeated a page cursor');
      }
      final rows = <Object,T>{if (!reset) ..._rows};
      for (final item in page.items) {
        rows[id(item)] = item;
      }
      if (reset) _seen.clear();
      _rows = rows;
      _cursor = page.next;
      _done = _cursor == null;
      if (!_done) _seen.add(_cursor!);
    } catch (e) {
      if (ticket == _generation) _error = e;
    } finally {
      if (ticket == _generation) {
        _busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    _generation++;
    super.dispose();
  }
}
