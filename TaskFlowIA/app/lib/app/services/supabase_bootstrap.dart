import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseBootstrap {
  static const String url = 'https://okhdzvsggnuyotyatebs.supabase.co';
  static const String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9raGR6dnNnZ251eW90eWF0ZWJzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMwNTcyODEsImV4cCI6MjA4ODYzMzI4MX0.QVDYg7Hz_odjmXK69ayLDvYB6FsGTDlU9vA4HzVkSuc';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) {
      return;
    }

    await Supabase.initialize(url: url, anonKey: anonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
