import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

final supabaseClientProvider = riverpod.Provider<supabase.SupabaseClient>((ref) {
  return supabase.Supabase.instance.client;
});