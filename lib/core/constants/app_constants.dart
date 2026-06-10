class AppConstants {
  static const String supabaseUrl =
      'https://unnigtdgawmivdhqnnlw.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVubmlndGRnYXdtaXZkaHFubmx3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3MjAwMDAwMDAsImV4cCI6MjAzNTU3NjAwMH0.fake-key-for-demo';

  static const int xpPerCorrect = 10;
  static const int splashDuration = 2;

  // Routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String practice = '/practice';
  static const String vocabulary = '/vocabulary';
  static const String vocabDetail = '/vocabulary/:id';
  static const String flashcard = '/flashcard';
  static const String quiz = '/quiz';
  static const String profile = '/profile';
}
