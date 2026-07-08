import 'dart:async';

/// Broadcasts a single event when the refresh-token flow fails, so the
/// presentation layer (AuthBloc) can force-logout regardless of which
/// screen/request triggered the 401.
class SessionExpiredNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() => _controller.add(null);

  void dispose() => _controller.close();
}
