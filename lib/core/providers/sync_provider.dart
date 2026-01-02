import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/sync_service.dart';
import '../network/supabase_client.dart';
import '../../features/task/domain/models/task.dart';
import '../../features/attendance/data/attendance_repository.dart';
import '../../features/report/data/report_repository.dart';
import 'auth_provider.dart';
import '../../features/task/data/task_repository.dart';



final syncProvider = StateNotifierProvider<SyncNotifier, AsyncValue<void>>(
  (ref) => SyncNotifier(ref),
);

class SyncNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  late SyncService _syncService;

  SyncNotifier(this.ref) : super(const AsyncValue.data(null)) {
    _initializeSyncService();
  }

  void _initializeSyncService() {
    final client = ref.read(supabaseClientProvider);
    final taskRepository = ref.read(taskRepositoryProvider);
    final attendanceRepository = ref.read(attendanceRepositoryProvider);
    final reportRepository = ref.read(reportRepositoryProvider);

    _syncService = SyncService(
      client: client,
      taskRepository: taskRepository,
      attendanceRepository: attendanceRepository,
      reportRepository: reportRepository,
    );
  }

  Future<void> syncAllData() async {
    state = const AsyncValue.loading();
    try {
      await _syncService.syncAllData();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> checkPendingActions() async {
    await _syncService.checkPendingActions();
  }

  Future<bool> isConnected() async {
    return await _syncService.isConnected();
  }
}