/// Supabase configuration
/// 
/// Replace these values with your actual Supabase project credentials
class SupabaseConfig {
  static const String supabaseUrl = 'https://zicbsbdracevjgndzldw.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InppY2JzYmRyYWNldmpnbmR6bGR3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk3NDE1MTksImV4cCI6MjA3NTMxNzUxOX0.vxr1xVh9N6KXuYLAQ6fMUzrAaRzw59RDZuB0WZXlrCI';

   // Quick check to ensure configuration is set
  static bool get isConfigured => 
      supabaseUrl != 'YOUR_SUPABASE_URL' && 
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY';
}
