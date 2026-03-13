import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:practicas_pm_ai/shared/services/supabase_client.dart';

/// Clase base para todos los repositorios de la aplicaciÃ³n.
///
/// Expone [client] para que las subclases puedan realizar
/// consultas a Supabase sin necesidad de importar el singleton
/// directamente en cada fichero.
abstract class BaseRepository {
  /// Cliente Supabase inicializado. Disponible una vez que
  /// `Supabase.initialize()` ha sido invocado en `main.dart`.
  SupabaseClient get client => supabaseClient;
}
