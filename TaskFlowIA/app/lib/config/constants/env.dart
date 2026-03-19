import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Carga las variables de entorno desde el archivo `.env`.
/// Asegúrate de que `.env` est declarado en assets en pubspec.yaml
/// y de llamar a `await dotenv.load()` antes de usar esta clase.
class Env {
  Env._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Lanza una excepcin si alguna variable requerida est vaca.
  /// Llamar una única vez al arrancar la aplicacin.
  static void validate() {
    if (supabaseUrl.isEmpty) {
      throw StateError('SUPABASE_URL est vaca. Revisa el archivo .env');
    }
    if (supabaseAnonKey.isEmpty) {
      throw StateError('SUPABASE_ANON_KEY est vaca. Revisa el archivo .env');
    }
  }
}
