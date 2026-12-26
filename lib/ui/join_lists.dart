import 'dart:async';

/// The lists of all [streams] as one list, in the order given. Emits once every
/// stream has, and again after every change. Passes on every error.
Stream<List<T>> joinLists<T>(List<Stream<List<T>>> streams) =>
    Stream.multi((listener) {
      final latest = List<List<T>?>.filled(streams.length, null);
      final subscriptions = [
        for (final (index, stream) in streams.indexed)
          stream.listen((list) {
            latest[index] = list;
            if (latest.contains(null)) return;
            listener.add([for (final list in latest) ...?list]);
          }, onError: listener.addError),
      ];
      listener.onCancel = () =>
          Future.wait([for (final each in subscriptions) each.cancel()]);
    });
