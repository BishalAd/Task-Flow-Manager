import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';

class AuthDebug {
  static Future<void> printAuthState() async {
    final client = Supabase.instance.client;
    final session = client.auth.currentSession;
    final user = client.auth.currentUser;
    
    print('=== AUTH STATE ===');
    print('Is initialized: ${Supabase.instance.isInitialized}');
    print('Has session: ${session != null}');
    print('Has user: ${user != null}');
    print('User email: ${user?.email}');
    print('User ID: ${user?.id}');
    print('Session expires: ${session?.expiresAt}');
    print('==================');
  }
  
  static Future<void> testSignIn(String email, String password) async {
    try {
      print('Attempting sign in with: $email');
      
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      print('✓ Sign in successful!');
      print('  User ID: ${response.user?.id}');
      print('  Email: ${response.user?.email}');
      print('  Session created: ${response.session != null}');
      
      // Immediately check state
      await printAuthState();
      
    } on AuthException catch (e) {
      print('✗ Auth error: ${e.message}');
    } catch (e) {
      print('✗ General error: $e');
    }
  }
}