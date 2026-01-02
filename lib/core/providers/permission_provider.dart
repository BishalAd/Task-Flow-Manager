import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../error/failures.dart';
import 'auth_provider.dart';
import 'profile_provider.dart';

final permissionProvider = StateNotifierProvider<PermissionNotifier, AsyncValue<Map<String, bool>>>(
  (ref) => PermissionNotifier(ref),
);

class PermissionNotifier extends StateNotifier<AsyncValue<Map<String, bool>>> {
  final Ref ref;
  
  PermissionNotifier(this.ref) : super(const AsyncValue.data({})) {
    _loadPermissions();
  }
  
  Future<void> _loadPermissions() async {
    final user = ref.watch(authProvider).value;
    final profile = ref.watch(profileProvider).value;
    
    if (user == null || profile == null) {
      state = const AsyncValue.data({});
      return;
    }
    
    // If admin, grant all permissions
    if (profile.isAdmin) {
      state = AsyncValue.data({
        'can_create_tasks': true,
        'can_assign_tasks': true,
        'can_manage_reports': true,
        'can_export_data': true,
      });
      return;
    }
    
    state = const AsyncValue.loading();
    
    try {
      final response = await Supabase.instance.client
          .from('employee_permissions')
          .select()
          .eq('employee_id', user.id)
          .eq('is_deleted', false)
          .single();
      
      final permissions = {
        'can_create_tasks': response['can_create_tasks'] as bool,
        'can_assign_tasks': response['can_assign_tasks'] as bool,
        'can_manage_reports': response['can_manage_reports'] as bool,
        'can_export_data': response['can_export_data'] as bool,
      };
      
      state = AsyncValue.data(permissions);
    } catch (e) {
      // If no permissions found, default to false
      state = AsyncValue.data({
        'can_create_tasks': false,
        'can_assign_tasks': false,
        'can_manage_reports': false,
        'can_export_data': false,
      });
    }
  }
  
  bool hasPermission(String permissionName) {
    return state.value?[permissionName] ?? false;
  }
  
  Future<void> updatePermissions({
    required String employeeId,
    required bool canCreateTasks,
    required bool canAssignTasks,
    required bool canManageReports,
    required bool canExportData,
  }) async {
    try {
      await Supabase.instance.client
          .from('employee_permissions')
          .upsert({
            'employee_id': employeeId,
            'can_create_tasks': canCreateTasks,
            'can_assign_tasks': canAssignTasks,
            'can_manage_reports': canManageReports,
            'can_export_data': canExportData,
            'granted_by': ref.read(authProvider).value?.id,
          });
      
      _loadPermissions();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  void refresh() {
    _loadPermissions();
  }
}