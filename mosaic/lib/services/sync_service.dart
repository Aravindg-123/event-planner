import 'dart:async';

/// Sync status enum representing local-first PowerSync states.
enum SyncStatus { syncing, synced, offline }

/// Stub service representing the PowerSync + Supabase local-first layer.
///
/// In production this would:
///  - Initialize power_sync with your Supabase endpoint
///  - Monitor connectivity changes and DB sync events
///  - Expose a reactive stream of SyncStatus
class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  // ---------------------------------------------------------------------------
  // Connectivity simulation (replace with real connectivity_plus + PowerSync)
  // ---------------------------------------------------------------------------
  final _statusController = StreamController<SyncStatus>.broadcast();
  SyncStatus _current = SyncStatus.syncing;

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus get currentStatus => _current;

  /// Call this once at app startup (replaces PowerSync.initialize()).
  Future<void> init() async {
    // Simulate initial sync handshake with remote Supabase
    await Future.delayed(const Duration(seconds: 2));
    _emit(SyncStatus.synced);

    // TODO: Replace with real PowerSync status listener:
    // PowerSync.instance.statusStream.listen((status) {
    //   _emit(status.connected ? SyncStatus.synced : SyncStatus.offline);
    // });
  }

  /// Simulate going offline (called from debug menus / real connectivity loss).
  void simulateOffline() => _emit(SyncStatus.offline);

  /// Simulate coming back online.
  void simulateOnline() => _emit(SyncStatus.synced);

  void _emit(SyncStatus status) {
    _current = status;
    _statusController.add(status);
  }

  void dispose() => _statusController.close();
}
