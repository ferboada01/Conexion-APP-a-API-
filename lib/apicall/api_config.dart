// ===========================================================================
// api_config.dart
// Aquí guardamos, en UN SOLO LUGAR, los datos del servidor (la API).
//
// ¿Por qué en un archivo aparte?
//   Si mañana el servidor cambia de dirección, solo cambiamos ESTE archivo
//   y toda la app sigue funcionando. Es como tener la dirección de la
//   pizzería pegada en la refrigeradora: si se muda, cambias un papel.
// ===========================================================================

/// Datos fijos (constantes) para conectarnos con la API.
///
/// "static const" significa:
///   - static → se usa sin crear un objeto: ApiConfig.urlBase
///   - const  → el valor nunca cambia mientras la app corre.
class ApiConfig {
  // Constructor privado: nadie necesita crear objetos de esta clase,
  // solo leer sus constantes. El "_" lo hace privado.
  ApiConfig._();

  /// Dirección base del servidor.
  ///   http://          → protocolo SIN cifrar (no es https).
  ///   209.126.106.199  → la IP (el "número de casa") del servidor.
  ///   :8086            → el puerto (la "puerta" de esa casa).
  ///   /api             → la carpeta donde viven los servicios.
  static const String urlBase = 'http://209.126.106.199:8086/api';

  /// Ruta del servicio de inicio de sesión.
  /// Unida a urlBase queda:
  ///   http://209.126.106.199:8086/api/Acceso/Login
  static const String rutaLogin = '/Acceso/Login';

  /// Tiempo máximo que esperamos la respuesta del servidor.
  /// Si en 15 segundos no contesta, nos rendimos y avisamos al usuario
  /// (así la app no se queda "colgada" esperando para siempre).
  static const Duration tiempoEspera = Duration(seconds: 15);
}
