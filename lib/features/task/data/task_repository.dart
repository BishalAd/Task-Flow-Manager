import 'package:supabase_flutter/supabase_flutter.dart';
import '../../auth/domain/models/profile.dart';
import '../domain/models/task.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/date_utils.dart';

class TaskRepository {
  final SupabaseClient _client;

  TaskRepository(this._client);

  Future<Task> createTask(Task task) async {
    try {
      final response = await _client
          .from('tasks')
          .insert({
            'title': task.title,
            'description': task.description,
            'priority': task.priority,
            'status': task.status,
            'due_date': AppDateUtils.formatDate(task.dueDate),
            'assigned_date': AppDateUtils.formatDate(task.assignedDate),
            'created_by': task.createdBy,
            'assigned_to': task.assignedTo,
            'is_for_all_employees': task.isForAllEmployees,
            'estimated_hours': task.estimatedHours,
            'actual_hours': task.actualHours,
          })
          .select()
          .single();

      return Task.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<Task> updateTask(Task task) async {
    try {
      final response = await _client
          .from('tasks')
          .update({
            'title': task.title,
            'description': task.description,
            'priority': task.priority,
            'status': task.status,
            'due_date': AppDateUtils.formatDate(task.dueDate),
            'assigned_to': task.assignedTo,
            'is_for_all_employees': task.isForAllEmployees,
            'estimated_hours': task.estimatedHours,
            'actual_hours': task.actualHours,
            'completed_at': task.completedAt?.toIso8601String(),
          })
          .eq('id', task.id)
          .select()
          .single();

      return Task.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _client.from('tasks').update({
        'is_deleted': true,
        'deleted_at': DateTime.now().toIso8601String()
      }).eq('id', taskId);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<Task> getTask(String taskId) async {
    try {
      final response = await _client
          .from('tasks')
          .select(
              '*, creator:profiles!tasks_created_by_fkey(*), assignee:profiles!tasks_assigned_to_fkey(*)')
          .eq('id', taskId)
          .eq('is_deleted', false)
          .single();

      final taskData = response as Map<String, dynamic>;
      final task = Task.fromJson(taskData);

      final creatorData = taskData['creator'] as Map<String, dynamic>;
      final creator = Profile.fromJson(creatorData);

      Profile? assignee;
      if (taskData['assignee'] != null) {
        final assigneeData = taskData['assignee'] as Map<String, dynamic>;
        assignee = Profile.fromJson(assigneeData);
      }

      return Task(
        id: task.id,
        title: task.title,
        description: task.description,
        priority: task.priority,
        status: task.status,
        dueDate: task.dueDate,
        assignedDate: task.assignedDate,
        createdBy: task.createdBy,
        assignedTo: task.assignedTo,
        isForAllEmployees: task.isForAllEmployees,
        completedAt: task.completedAt,
        estimatedHours: task.estimatedHours,
        actualHours: task.actualHours,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        assigneeProfile: assignee,
      );
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<List<Task>> getTasks({
    String? assignedTo,
    String? createdBy,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
    String? priority,
    bool? isForAllEmployees,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      // 1️⃣ FILTER BUILDER
      final filterQuery = _client
          .from('tasks')
          .select(
            '*, creator:profiles!tasks_created_by_fkey(*), assignee:profiles!tasks_assigned_to_fkey(*)',
          )
          .eq('is_deleted', false);

      // 2️⃣ APPLY FILTERS
      if (assignedTo != null) {
        filterQuery.eq('assigned_to', assignedTo);
      }

      if (createdBy != null) {
        filterQuery.eq('created_by', createdBy);
      }

      if (startDate != null) {
        filterQuery.gte(
          'due_date',
          AppDateUtils.formatDate(startDate),
        );
      }

      if (endDate != null) {
        filterQuery.lte(
          'due_date',
          AppDateUtils.formatDate(endDate),
        );
      }

      if (statuses != null && statuses.isNotEmpty) {
        filterQuery.in_('status', statuses);
      }

      if (priority != null) {
        filterQuery.eq('priority', priority);
      }

      if (isForAllEmployees != null) {
        filterQuery.eq('is_for_all_employees', isForAllEmployees);
      }

      // 3️⃣ TRANSFORMS LAST
      final response = await filterQuery
          .order('due_date', ascending: true)
          .range(offset, offset + limit - 1);

      final tasksData = response as List<dynamic>;

      return tasksData.map((data) {
        final taskData = data as Map<String, dynamic>;
        final task = Task.fromJson(taskData);

        Profile? assignee;
        if (taskData['assignee'] != null) {
          assignee =
              Profile.fromJson(taskData['assignee'] as Map<String, dynamic>);
        }

        return task.copyWith(assigneeProfile: assignee);
      }).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<List<Task>> getTodayTasks(String userId) async {
    final today = AppDateUtils.today();

    return getTasks(
      assignedTo: userId,
      startDate: today,
      endDate: today,
      statuses: ['pending', 'in_progress', 'revision', 'mistake'],
    );
  }

  Future<void> assignTaskToUser(
      String taskId, String userId, String assignedBy) async {
    try {
      await _client.from('task_assignments').insert({
        'task_id': taskId,
        'user_id': userId,
        'assigned_by': assignedBy,
      });
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Future<void> removeTaskAssignment(String taskId, String userId) async {
    try {
      await _client
          .from('task_assignments')
          .update({'is_deleted': true})
          .eq('task_id', taskId)
          .eq('user_id', userId)
          .eq('is_deleted', false);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }

  Stream<List<Task>> watchTasks({
    String? assignedTo,
    String? createdBy,
    DateTime? startDate,
    DateTime? endDate,
    List<String>? statuses,
  }) {
    final filterQuery = _client
        .from('tasks')
        .select(
          '*, creator:profiles!tasks_created_by_fkey(*), assignee:profiles!tasks_assigned_to_fkey(*)',
        )
        .eq('is_deleted', false);

    if (assignedTo != null) {
      filterQuery.eq('assigned_to', assignedTo);
    }

    if (createdBy != null) {
      filterQuery.eq('created_by', createdBy);
    }

    if (startDate != null) {
      filterQuery.gte(
        'due_date',
        AppDateUtils.formatDate(startDate),
      );
    }

    if (endDate != null) {
      filterQuery.lte(
        'due_date',
        AppDateUtils.formatDate(endDate),
      );
    }

    if (statuses != null && statuses.isNotEmpty) {
      filterQuery.in_('status', statuses);
    }

    return filterQuery
        .order('due_date', ascending: true)
        .asStream()
        .map((response) {
      final tasksData = response as List<dynamic>;
      return tasksData.map((data) {
        final taskData = data as Map<String, dynamic>;
        final task = Task.fromJson(taskData);

        Profile? assignee;
        if (taskData['assignee'] != null) {
          assignee =
              Profile.fromJson(taskData['assignee'] as Map<String, dynamic>);
        }

        return task.copyWith(assigneeProfile: assignee);
      }).toList();
    });
  }
}
