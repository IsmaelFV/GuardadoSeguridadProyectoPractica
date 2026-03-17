import 'package:supabase_flutter/supabase_flutter.dart';



import './supabase_client.dart';



/// Clase base para todos los repositorios de la aplicación.

///

/// Expone [client] para que las subclases puedan realizar

/// consultas a Supabase sin necesidad de importar el singleton

/// directamente en cada fichero.

abstract class BaseRepository {

  /// Cliente Supabase inicializado. Disponible una vez que

  /// `Supabase.initialize()` ha sido invocado en `main.dart`.

  SupabaseClient get client => supabaseClient;

}

