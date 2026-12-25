import 'package:collector/domain/draft_capture.dart';

/// Keeps the draft in memory, so screen tests need no database.
class FakeDraftCaptureDataAccess implements DraftCaptureDataAccess {
  FakeDraftCaptureDataAccess([this.draft = const DraftCapture()]);

  DraftCapture draft;

  /// While true, reading, saving and clearing all fail.
  bool failing = false;

  @override
  Future<DraftCapture> read() async {
    _failIfAsked();
    return draft;
  }

  @override
  Future<void> save(DraftCapture draft) async {
    _failIfAsked();
    this.draft = draft;
  }

  @override
  Future<void> clear() => save(const DraftCapture());

  void _failIfAsked() {
    if (failing) throw StateError('storage unavailable');
  }
}
