import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/task_repository.dart';
import '../../domain/models/task.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/network/supabase_client.dart';

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../data/task_repository.dart';
// import '../domain/models/task.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return TaskRepository(client);
});

final tasksProvider = StateNotifierProvider<TaskNotifier, AsyncValue<List<Task>>>(
  (ref) => TaskNotifier(ref),
);

class TaskNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final Ref ref;
  
  TaskNotifier(this.ref) : super(const AsyncValue.data([]));
  
  Future<void> loadTasks({
    String? assignedTo,
    String? createdBy,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
    String? priority,
    bool? isForAllEmployees,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(taskRepositoryProvider);
      final tasks = await repository.getTasks(
        assignedTo: assignedTo,
        createdBy: createdBy,
        startDate: startDate,
        endDate: endDate,
        statuses: statuses,
        priority: priority,
        isForAllEmployees: isForAllEmployees,
      );
      state = AsyncValue.data(tasks);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
  
  Future<Task> createTask(Task task) async {
    final repository = ref.read(taskRepositoryProvider);
    final createdTask = await repository.createTask(task);
    
    state.whenData((tasks) {
      state = AsyncValue.data([createdTask, ...tasks]);
    });
    
    return createdTask;
  }
  
  Future<Task> updateTask(Task task) async {
    final repository = ref.read(taskRepositoryProvider);
    final updatedTask = await repository.updateTask(task);
    
    state.whenData((tasks) {
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        final newTasks = List<Task>.from(tasks);
        newTasks[index] = updatedTask;
        state = AsyncValue.data(newTasks);
      }
    });
    
    return updatedTask;
  }
  
  Future<void> deleteTask(String taskId) async {
    final repository = ref.read(taskRepositoryProvider);
    await repository.deleteTask(taskId);
    
    state.whenData((tasks) {
      state = AsyncValue.data(tasks.where((t) => t.id != taskId).toList());
    });
  }
  
  Future<void> assignTask(String taskId, String userId) async {
    final repository = ref.read(taskRepositoryProvider);
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) throw Exception('Not authenticated');
    
    await repository.assignTaskToUser(taskId, userId, currentUser.id);
  }
  
  Future<List<Task>> getTodayTasks() async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser == null) return [];
    
    final repository = ref.read(taskRepositoryProvider);
    return repository.getTodayTasks(currentUser.id);
  }
  
  void clear() {
    state = const AsyncValue.data([]);
  }
}