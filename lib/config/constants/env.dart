/// Carga las variables de entorno necesarias para la aplicación.
///
/// Los valores se inyectan en tiempo de compilación mediante `--dart-define`:
///   flutter run --dart-define=SUPABASE_URL=https://... --dart-define=SUPABASE_ANON_KEY=eyJ...
///
/// En desarrollo local, añade un archivo `.env` y usa un script o la configuración
/// de VS Code / Android Studio para pasar los valores automáticamente.
class Env {
  Env._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Lanza una excepción si alguna variable requerida está vacía.
  /// Llamar una única vez al arrancar la aplicación.
  static void validate() {
    if (supabaseUrl.isEmpty) {
      throw StateError(
        'SUPABASE_URL está vacía. '
        'Pásala con --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co',
      );
    }
    if (supabaseAnonKey.isEmpty) {
      throw StateError(
        'SUPABASE_ANON_KEY está vacía. '
        'Pásala con --dart-define=SUPABASE_ANON_KEY=eyJ...',
      );
    }
  }
}
