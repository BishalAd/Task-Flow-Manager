import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/failures.dart';
import '../../domain/models/profile.dart';
import '../../../../core/providers/auth_provider.dart';


final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<Profile?>>(
  (ref) => ProfileNotifier(ref),
);

class ProfileNotifier extends StateNotifier<AsyncValue<Profile?>> {
  final Ref ref;
  
  ProfileNotifier(this.ref) : super(const AsyncValue.data(null)) {
    _loadProfile();
  }
  
  Future<void> _loadProfile() async {
    final user = ref.watch(authProvider).value;
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }
    
    state = const AsyncValue.loading();
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single()
          .limit(1);
      
      final profile = Profile.fromJson(response);
      state = AsyncValue.data(profile);
    } catch (e) {
      state = AsyncValue.error(Failure(e.toString()), StackTrace.current);
    }
  }
  
  Future<void> updateProfile(Profile profile) async {
    try {
      await Supabase.instance.client
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
      
      state = AsyncValue.data(profile);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<Profile> getProfile(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return Profile.fromJson(response);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<List<Profile>> getAllEmployees() async {
    try {
      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('role', 'employee')
          .eq('is_active', true)
          .eq('is_deleted', false)
          .order('full_name');
      
      return (response as List).map((e) => Profile.fromJson(e)).toList();
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<void> createEmployee(Profile profile, String password) async {
    try {
      final authResponse = await Supabase.instance.client.auth.admin.createUser(
        AdminUserAttributes(
          email: profile.email,
          password: password,
          emailConfirm: true,
        ),
      );
      
      await Supabase.instance.client
          .from('profiles')
          .update({
            'full_name': profile.fullName,
            'department': profile.department,
            'position': profile.position,
            'phone': profile.phone,
            'role': 'employee',
          })
          .eq('id', authResponse.user!.id);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<void> updateEmployee(Profile profile) async {
    try {
      await Supabase.instance.client
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  Future<void> deleteEmployee(String userId) async {
    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'is_deleted': true, 'deleted_at': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (e) {
      throw DatabaseFailure(e.toString());
    }
  }
  
  void refresh() {
    _loadProfile();
  }
}