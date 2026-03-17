import 'package:supabase_flutter/supabase_flutter.dart';

/// Expone el cliente Supabase inicializado como singleton.
///
/// `Supabase.initialize()` debe haberse llamado en `main.dart`
/// antes de acceder a este getter.
SupabaseClient get supabaseClient => Supabase.instance.client;
