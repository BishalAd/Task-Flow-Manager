import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/error/failures.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>(
  (ref) => AuthNotifier(ref),
);

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final Ref ref;
  
  AuthNotifier(this.ref) : super(const AsyncValue.data(null)) {
    _init();
  }
  
  void _init() {
    final client = Supabase.instance.client;
    final currentUser = client.auth.currentUser;
    state = AsyncValue.data(currentUser);
    
    client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      state = AsyncValue.data(session?.user);
    });
  }
  
  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = AsyncValue.data(response.user);
    } on AuthException catch (e) {
      state = AsyncValue.error(AuthFailure(e.message), StackTrace.current);
    } catch (e) {
      state = AsyncValue.error(Failure(e.toString()), StackTrace.current);
    }
  }
  
  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(Failure(e.toString()), StackTrace.current);
    }
  }
  
  Future<void> updatePassword(String newPassword) async {
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } catch (e) {
      throw Failure(e.toString());
    }
  }
}