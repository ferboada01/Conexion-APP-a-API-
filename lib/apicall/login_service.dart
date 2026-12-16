// ===========================================================================
// login_service.dart
// El "SERVICIO" de login: es la parte del código que de verdad habla con
// el servidor por internet.
//
// Analogía: la pantalla de login es el CLIENTE de un restaurante, y este
// servicio es el MESERO. El cliente no entra a la cocina (el servidor);
// le da el pedido al mesero, el mesero lo lleva, espera y trae la respuesta.
//
// Pasos que hace iniciarSesion():
//   1. Arma la dirección completa (Uri).
//   2. Convierte los datos a JSON (el "idioma" que entiende la API).
//   3. Envía una petición POST con el paquete http.
//   4. Espera la respuesta (máximo ApiConfig.tiempoEspera).
//   5. Revisa el código de estado (200 = OK, 400/401 = datos malos, etc.).
//   6. Convierte el JSON de respuesta en un objeto Dart (LoginResponse).
//   7. Si algo falla, devuelve un mensaje claro en vez de "romper" la app.
// ===========================================================================

// dart:convert trae jsonEncode (Dart → texto JSON) y jsonDecode (JSON → Dart).
import 'dart:convert';

// dart:async trae TimeoutException (el error de "se acabó el tiempo").
import 'dart:async';

// El paquete http (lo agregamos en pubspec.yaml). Le ponemos el apodo
// "http" para escribir http.post(...) y saber de dónde viene.
import 'package:http/http.dart' as http;

// Nuestros propios archivos: la configuración y los modelos.
import 'package:primer_proyecto_movile_apps/apicall/api_config.dart';
import 'package:primer_proyecto_movile_apps/apicall/login_modelos.dart';

/// Resultado que el servicio le entrega a la pantalla.
///
/// Siempre devolvemos un LoginResultado (nunca lanzamos errores hacia la
/// pantalla). Así la pantalla solo pregunta: ¿exito es true o false?
class LoginResultado {
  /// true si el servidor aceptó el usuario y la clave.
  final bool exito;

  /// Texto para mostrarle al usuario en el modal.
  final String mensaje;

  /// Los datos que devolvió el servidor (solo si exito es true).
  final LoginResponse? datos;

  /// Constructor con parámetros nombrados.
  const LoginResultado({
    required this.exito,
    required this.mensaje,
    this.datos,
  });
}

/// El "mesero" que lleva el pedido de login al servidor.
class LoginService {
  /// El cliente http que hace las peticiones.
  /// Lo recibimos en el constructor (opcional) para poder cambiarlo en
  /// pruebas automáticas; si no nos dan uno, creamos uno normal.
  final http.Client _cliente;

  /// Constructor. "cliente ?? http.Client()" significa:
  /// "usa el cliente que me dieron; si no me dieron ninguno (null),
  ///  crea uno nuevo".
  LoginService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  /// Envía el usuario y la clave a la API y devuelve el resultado.
  ///
  /// "async" = esta función tarda (va por internet) y no bloquea la pantalla.
  /// `Future<LoginResultado>` = "te PROMETO un LoginResultado más adelante".
  Future<LoginResultado> iniciarSesion({
    required String usuario,
    required String clave,
  }) async {
    // ---------------------------------------------------------------------
    // PASO 1: Armamos la dirección completa.
    // Uri.parse convierte el texto en una dirección que http entiende.
    // ---------------------------------------------------------------------
    final url = Uri.parse('${ApiConfig.urlBase}${ApiConfig.rutaLogin}');

    // ---------------------------------------------------------------------
    // PASO 2: Preparamos el "pedido" (el cuerpo de la petición).
    // LoginRequest → Map (toJson) → texto JSON (jsonEncode).
    // ---------------------------------------------------------------------
    // (La pantalla llama "usuario" al dato; la API lo llama "email".)
    final pedido = LoginRequest(email: usuario, clave: clave);
    final cuerpo = jsonEncode(pedido.toJson());

    // try / on / catch: "intenta esto; si sale un error, atrápalo aquí".
    try {
      // -------------------------------------------------------------------
      // PASO 3 y 4: Enviamos la petición POST y esperamos la respuesta.
      //   headers → la "etiqueta del sobre": avisamos que mandamos JSON
      //             y que queremos recibir JSON.
      //   body    → el contenido del sobre (el JSON).
      //   .timeout(...) → si tarda más de lo permitido, lanza
      //                   TimeoutException.
      //   await   → "espera aquí hasta que llegue la respuesta".
      // -------------------------------------------------------------------
      final respuesta = await _cliente
          .post(
            url,
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Accept': 'application/json',
            },
            body: cuerpo,
          )
          .timeout(ApiConfig.tiempoEspera);

      // -------------------------------------------------------------------
      // PASO 5: Revisamos el CÓDIGO DE ESTADO (statusCode).
      //   200-299 → todo bien.
      //   400     → pedido mal armado (Bad Request).
      //   401     → usuario o clave incorrectos (Unauthorized).
      //   404     → la dirección no existe.
      //   500+    → el servidor tuvo un problema interno.
      // -------------------------------------------------------------------

      // utf8.decode(bodyBytes) lee el texto respetando tildes y la ñ.
      final textoRespuesta = utf8.decode(respuesta.bodyBytes);

      if (respuesta.statusCode >= 200 && respuesta.statusCode < 300) {
        // -----------------------------------------------------------------
        // PASO 6: Convertimos el JSON de la respuesta en un objeto Dart.
        // jsonDecode convierte el texto en un Map<String, dynamic>.
        // -----------------------------------------------------------------
        final mapa = jsonDecode(textoRespuesta) as Map<String, dynamic>;
        final datos = LoginResponse.fromJson(mapa);

        // ¡OJO! Esta API responde 200 incluso cuando la clave está mal:
        // lo que cambia es "isSuccess" (true o false) dentro del JSON.
        // Por eso NO basta con mirar el statusCode: revisamos datos.exito.
        if (!datos.exito) {
          return LoginResultado(
            exito: false,
            mensaje: datos.mensaje ?? 'Usuario o clave incorrectos.',
          );
        }

        return LoginResultado(
          exito: true,
          mensaje: datos.mensaje ?? 'Iniciaste sesión correctamente.',
          datos: datos,
        );
      }

      // Si llegamos aquí, el código NO fue 2xx: algo salió mal.
      return LoginResultado(
        exito: false,
        mensaje: _mensajeSegunEstado(respuesta.statusCode, textoRespuesta),
      );
    }
    // ---------------------------------------------------------------------
    // PASO 7: Manejo de errores. Cada "on" atrapa un tipo de problema.
    // ---------------------------------------------------------------------
    on TimeoutException {
      // El servidor no contestó a tiempo.
      return const LoginResultado(
        exito: false,
        mensaje: 'El servidor tardó demasiado en responder. '
            'Inténtalo de nuevo.',
      );
    } on http.ClientException catch (e) {
      // Error del paquete http. En Android, si falta
      // usesCleartextTraffic, el mensaje suele decir "Cleartext HTTP
      // traffic ... not permitted".
      return LoginResultado(
        exito: false,
        mensaje: 'Error de conexión: ${e.message}',
      );
    } on FormatException {
      // El servidor respondió algo que NO es JSON válido.
      return const LoginResultado(
        exito: false,
        mensaje: 'El servidor respondió en un formato inesperado.',
      );
    } catch (e) {
      // Cualquier otro error que no esperábamos.
      return LoginResultado(
        exito: false,
        mensaje: 'Ocurrió un error inesperado: $e',
      );
    }
  }

  /// Traduce un código de estado a un mensaje entendible.
  /// Si el servidor mandó su propio mensaje dentro del JSON, lo usamos.
  String _mensajeSegunEstado(int codigo, String texto) {
    // Intentamos leer el mensaje que mandó el servidor (si lo hay).
    final mensajeServidor = LoginResponse.mensajeDesdeTexto(texto);
    if (mensajeServidor != null) return mensajeServidor;

    // switch con "=>" elige un texto según el código.
    return switch (codigo) {
      400 => 'Los datos enviados no son válidos.',
      401 => 'Usuario o clave incorrectos.',
      403 => 'No tienes permiso para entrar.',
      404 => 'No se encontró el servicio de login en el servidor.',
      >= 500 => 'El servidor tuvo un problema. Inténtalo más tarde.',
      _ => 'No se pudo iniciar sesión (código $codigo).',
    };
  }
}
