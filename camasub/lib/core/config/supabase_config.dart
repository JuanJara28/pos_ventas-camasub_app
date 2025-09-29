import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://waujafodzycstdbvrsse.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndhdWphZm9kenljc3RkYnZyc3NlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTgwNjQ3MjksImV4cCI6MjA3MzY0MDcyOX0.NI-EdlPeBBpJ7Qk9VBHcv5kGhkJjHRneM1vTEzXLsIw';

  static late SupabaseClient supabase;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    supabase = Supabase.instance.client;
  }
}
