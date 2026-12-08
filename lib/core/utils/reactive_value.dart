// Tiny "behavior subject": holds a value and replays it to new listeners.
import 'dart:async';

class ReactiveValue<T> {
  ReactiveValue(this._value);

  T _value;
  final StreamController<T> _controller = StreamController<T>.broadcast();

  T get value => _value;

  set value(T next) {
    _value = next;
    _controller.add(next);
  }

  /// Emits the current value first, then every change.
  Stream<T> get stream => Stream<T>.multi((listener) {
        listener.add(_value);
        final sub = _controller.stream.listen(listener.add);
        listener.onCancel = sub.cancel;
      });
}
