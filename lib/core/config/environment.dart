class Environment {
  // Get values from dart defines or use defaults
  static String get supabaseUrl {
    const String defaultUrl = 'https://fngcpuvabyekjhaqdyyv.supabase.co';
    const String envUrl = String.fromEnvironment('SUPABASE_URL');
    return envUrl.isNotEmpty ? envUrl : defaultUrl;
  }
  
  static String get supabaseAnonKey {
    const String defaultKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZuZ2NwdXZhYnlla2poYXFkeXl2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcwMTc0ODMsImV4cCI6MjA4MjU5MzQ4M30.xlzxeVAH34Aryj1cznS7dTmv5nAB8xgfulsBY9Ldiqg';
    const String envKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    return envKey.isNotEmpty ? envKey : defaultKey;
  }
}