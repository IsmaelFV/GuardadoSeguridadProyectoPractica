import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Carga las variables de entorno desde el archivo `.env`.
/// Asegúrate de que `.env` esté declarado en assets en pubspec.yaml
/// y de llamar a `await dotenv.load()` antes de usar esta clase.
class Env {
  Env._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  /// Lanza una excepción si alguna variable requerida está vacía.
  /// Llamar una única vez al arrancar la aplicación.
  static void validate() {
    if (supabaseUrl.isEmpty) {
      throw StateError('SUPABASE_URL está vacía. Revisa el archivo .env');
    }
    if (supabaseAnonKey.isEmpty) {
      throw StateError('SUPABASE_ANON_KEY está vacía. Revisa el archivo .env');
    }
  }
}
